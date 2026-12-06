import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/nasabah_service.dart';
import 'cetak_service.dart';
import 'pdf/cetak_pdf.dart';

const String _identitasNote =
    '- Buku tabungan tidak akan tercetak, yang tercetak hanya identitas penabung saja\n'
    '- Hasil cetakan mungkin tidak sesuai dengan tampilan yang ada';

const String _sampulInstructions =
    '1. Masukkan kertas ukuran A4 atau F4 ke dalam printer!\n'
    '2. Kertas sebaiknya gunakan kertas tebal seperti karton atau paper\n'
    '3. Perbanyak Sampul Buku Tabungan di percetakan atau fotocopy\n'
    '4. Setelah diperbanyak, gunting kertas mengikuti garis titik-titik\n'
    '5. Lipat Kertas seperti amplop\n'
    '6. Rekatkan bagian yang harus dilem';

const String _bukuInstructions =
    '1. Masukkan kertas ukuran A4 atau F4 ke dalam printer!\n'
    '2. Kertas sebaiknya gunakan kertas tebal seperti karton atau paper\n'
    '3. Perbanyak Buku Tabungan di percetakan atau fotocopy\n'
    '4. Untuk penghematan Buku Tabungan bisa dicetak Double Side / bolak balik\n'
    '5. Setelah diperbanyak, gunting kertas mengikuti garis titik-titik\n'
    '6. Lipat Kertas menjadi 3 bagian, lihat tanda lipatan dipinggir buku tabungan';

class MasterBukuScreen extends ConsumerStatefulWidget {
  const MasterBukuScreen({super.key});

  @override
  ConsumerState<MasterBukuScreen> createState() => _MasterBukuScreenState();
}

class _MasterBukuScreenState extends ConsumerState<MasterBukuScreen> {
  final TextEditingController _nomorCtrl = TextEditingController();
  MasterBukuFilterMode _mode = MasterBukuFilterMode.semua;
  String? _selectedKelas;
  MasterBukuPreview? _preview;
  Uint8List? _pdfBytes;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshPreview();
  }

  @override
  void dispose() {
    _nomorCtrl.dispose();
    super.dispose();
  }

  Future<MasterBukuPreview?> _refreshPreview() async {
    final nomor = _mode == MasterBukuFilterMode.nomor
        ? int.tryParse(_nomorCtrl.text.trim())
        : null;
    final res = await ref
        .read(cetakServiceProvider)
        .loadMasterBukuPreview(
          mode: _mode,
          kelas: _selectedKelas,
          nomor: nomor,
        );
    if (!mounted) return null;
    switch (res) {
      case Ok<MasterBukuPreview>(:final value):
        setState(() => _preview = value);
        return value;
      case Err<MasterBukuPreview>(:final judul, :final pesan):
        await showError(context, judul, pesan);
        return null;
    }
  }

  Future<void> _cetakIdentitas() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final preview = await _refreshPreview();
      if (!mounted || preview == null) return;
      if (preview.items.isEmpty) {
        // TODO(spec): original FRMPRINTBUKU has no empty-customer message;
        // conservative guard.
        await showError(context, 'Data Kosong', 'Data nasabah belum tersedia.');
        return;
      }
      await showInfo(context, 'Catatan :', _identitasNote);
      if (!mounted) return;
      final bytes = await buildMasterIdentitasPdf(preview);
      if (!mounted) return;
      setState(() => _pdfBytes = bytes);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cetakSampul() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final preview = await _refreshPreview();
      if (!mounted || preview == null) return;
      await showInfo(context, 'Master Sampul Tabungan', _sampulInstructions);
      if (!mounted) return;
      final bytes = await buildMasterSampulPdf(preview);
      if (!mounted) return;
      setState(() => _pdfBytes = bytes);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cetakBuku() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final preview = await _refreshPreview();
      if (!mounted || preview == null) return;
      await showInfo(context, 'Master Buku Tabungan', _bukuInstructions);
      if (!mounted) return;
      final bytes = await buildMasterBukuPdf(preview);
      if (!mounted) return;
      setState(() => _pdfBytes = bytes);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final kelasNames = kelasRows.map((KelasRow k) => k.kelas).toList();
    if (_selectedKelas == null && kelasNames.isNotEmpty) {
      _selectedKelas = kelasNames.first;
    }

    final preview = _preview;
    final firstItem = (preview != null && preview.items.isNotEmpty)
        ? preview.items.first
        : null;
    final i1 = (preview?.settings.i1 ?? 0).clamp(0, 30);
    final i2 = (preview?.settings.i2 ?? 0).clamp(0, 10);

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Print Buku'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text(
                      'Cetak Identitas berdasarkan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    RadioGroup<MasterBukuFilterMode>(
                      groupValue: _mode,
                      onChanged: (MasterBukuFilterMode? v) {
                        if (v == null) return;
                        setState(() => _mode = v);
                        if (v != MasterBukuFilterMode.nomor) {
                          _refreshPreview();
                        }
                      },
                      child: Wrap(
                        children: <Widget>[
                          SizedBox(
                            width: 170,
                            child: RadioListTile<MasterBukuFilterMode>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: MasterBukuFilterMode.semua,
                              title: const Text('Semua Nasabah'),
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: RadioListTile<MasterBukuFilterMode>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: MasterBukuFilterMode.kelas,
                              title: const Text('Kelas'),
                            ),
                          ),
                          SizedBox(
                            width: 150,
                            child: RadioListTile<MasterBukuFilterMode>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: MasterBukuFilterMode.nomor,
                              title: const Text('No Rekening'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_mode == MasterBukuFilterMode.kelas &&
                        kelasNames.isNotEmpty) ...<Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: _selectedKelas,
                        decoration: const InputDecoration(
                          labelText: 'Kelas',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: kelasNames
                            .map(
                              (String k) => DropdownMenuItem<String>(
                                value: k,
                                child: Text(k),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          setState(() => _selectedKelas = v);
                          _refreshPreview();
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (_mode == MasterBukuFilterMode.nomor) ...<Widget>[
                      NumberField(
                        controller: _nomorCtrl,
                        decoration: const InputDecoration(
                          labelText: 'No Rekening',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _refreshPreview(),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        12 + i1 * 4.0,
                        10 + i2 * 5.0,
                        12,
                        10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (firstItem != null) ...<Widget>[
                            Text(
                              'No. Rek : ${firstItem.nomor}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              firstItem.nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              '> ${firstItem.kelas} <',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            if (firstItem.alamat.isNotEmpty)
                              Text(
                                firstItem.alamat,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            Text(
                              firstItem.sekolah,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            if (preview?.lastTrxTimeText != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                preview!.lastTrxTimeText!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                            if (preview?.lastTrxSummaryText != null)
                              Text(
                                preview!.lastTrxSummaryText!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                          ] else
                            const Text(
                              'Preview identitas nasabah',
                              style: TextStyle(color: Colors.black54),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        LvButton(
                          caption: 'Identitas Buku Tabungan',
                          icon: Icons.badge,
                          onPressed: _loading ? null : _cetakIdentitas,
                        ),
                        LvButton(
                          caption: 'Master Sampul Tabungan',
                          icon: Icons.book,
                          onPressed: _loading ? null : _cetakSampul,
                        ),
                        LvButton(
                          caption: 'Master Buku Tabungan',
                          icon: Icons.menu_book,
                          onPressed: _loading ? null : _cetakBuku,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _pdfBytes == null
                ? const Center(
                    child: Text('Pilih jenis cetak di atas untuk preview PDF'),
                  )
                : PdfPreview(
                    build: (_) async => _pdfBytes!,
                    allowPrinting: true,
                    allowSharing: true,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                  ),
          ),
        ],
      ),
    );
  }
}
