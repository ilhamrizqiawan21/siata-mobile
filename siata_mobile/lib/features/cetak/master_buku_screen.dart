import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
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
        setState(() => _loading = false);
        await showError(context, 'Data Kosong', 'Data nasabah belum tersedia.');
        return;
      }
      setState(() => _loading = false);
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
      setState(() => _loading = false);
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
      setState(() => _loading = false);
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
    final tokens = SiataTokens.of(context);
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

    return AppScaffold(
      title: 'Print Buku',
      subtitle: 'Operasional / Master Buku',
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final headerCard = Padding(
              padding: const EdgeInsets.fromLTRB(
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s2,
              ),
              child: SiataSectionCard(
                padding: const EdgeInsets.all(SiataSpacing.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Cetak Identitas berdasarkan',
                      style: SiataTypography.sm.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w700,
                      ),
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
                      const SizedBox(height: SiataSpacing.s2),
                    ],
                    if (_mode == MasterBukuFilterMode.nomor) ...<Widget>[
                      NumberField(
                        controller: _nomorCtrl,
                        decoration: const InputDecoration(
                          labelText: 'No Rekening',
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _refreshPreview(),
                      ),
                      const SizedBox(height: SiataSpacing.s2),
                    ],
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        12 + i1 * 4.0,
                        10 + i2 * 5.0,
                        12,
                        10,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.cardSubtle,
                        border: Border.all(color: tokens.border),
                        borderRadius: BorderRadius.circular(
                          SiataRadius.control,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (firstItem != null) ...<Widget>[
                            Text(
                              'No. Rek : ${firstItem.nomor}',
                              style: SiataTypography.sm.copyWith(
                                color: tokens.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              firstItem.nama,
                              style: SiataTypography.sm.copyWith(
                                color: tokens.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '> ${firstItem.kelas} <',
                              style: SiataTypography.sm.copyWith(
                                color: tokens.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (firstItem.alamat.isNotEmpty)
                              Text(
                                firstItem.alamat,
                                style: SiataTypography.sm.copyWith(
                                  color: tokens.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Text(
                              firstItem.sekolah,
                              style: SiataTypography.sm.copyWith(
                                color: tokens.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (preview?.lastTrxTimeText != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                preview!.lastTrxTimeText!,
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.textMuted,
                                ),
                              ),
                            ],
                            if (preview?.lastTrxSummaryText != null)
                              Text(
                                preview!.lastTrxSummaryText!,
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.textMuted,
                                ),
                              ),
                          ] else
                            Text(
                              'Preview identitas nasabah',
                              style: SiataTypography.xs.copyWith(
                                color: tokens.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    Wrap(
                      spacing: SiataSpacing.s2,
                      runSpacing: SiataSpacing.s2,
                      children: <Widget>[
                        SiataButton(
                          label: 'Identitas Buku Tabungan',
                          icon: Icons.badge_outlined,
                          minHeight: SiataSizes.compactButtonHeight,
                          onPressed: _loading ? null : _cetakIdentitas,
                        ),
                        SiataButton(
                          label: 'Master Sampul Tabungan',
                          variant: SiataButtonVariant.secondary,
                          icon: Icons.book_outlined,
                          minHeight: SiataSizes.compactButtonHeight,
                          onPressed: _loading ? null : _cetakSampul,
                        ),
                        SiataButton(
                          label: 'Master Buku Tabungan',
                          variant: SiataButtonVariant.secondary,
                          icon: Icons.menu_book_outlined,
                          minHeight: SiataSizes.compactButtonHeight,
                          onPressed: _loading ? null : _cetakBuku,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
            final previewArea = _pdfBytes == null
                ? const Padding(
                    padding: EdgeInsets.all(SiataSpacing.s4),
                    child: Center(
                      child: SiataStateView(
                        kind: SiataEmptyKind.empty,
                        title: 'Pilih jenis cetak di atas untuk preview PDF',
                      ),
                    ),
                  )
                : PdfPreview(
                    build: (_) async => _pdfBytes!,
                    allowPrinting: true,
                    allowSharing: true,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                  );
            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            if (box.maxHeight < 660 * scale) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    headerCard,
                    if (_pdfBytes == null)
                      previewArea
                    else
                      SizedBox(height: 280, child: previewArea),
                  ],
                ),
              );
            }
            return Column(
              children: <Widget>[
                headerCard,
                Expanded(child: previewArea),
              ],
            );
          },
        ),
      ),
    );
  }
}
