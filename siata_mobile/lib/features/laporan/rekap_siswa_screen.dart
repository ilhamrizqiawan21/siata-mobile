import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/nasabah_service.dart';
import 'laporan_models.dart';
import 'laporan_service.dart';
import 'pdf/report_base.dart';
import 'pdf/tabungan_reports_pdf.dart';

class RekapSiswaScreen extends ConsumerStatefulWidget {
  const RekapSiswaScreen({super.key});

  @override
  ConsumerState<RekapSiswaScreen> createState() => _RekapSiswaScreenState();
}

class _RekapSiswaScreenState extends ConsumerState<RekapSiswaScreen> {
  final TextEditingController _nomorController = TextEditingController();
  final FocusNode _nomorFocus = FocusNode();
  int? _nomorFilter;
  bool _loading = false;

  @override
  void dispose() {
    _nomorController.dispose();
    _nomorFocus.dispose();
    super.dispose();
  }

  void _onNomorChanged(String val) {
    setState(() => _nomorFilter = int.tryParse(val.trim()));
  }

  void _onDropdownChanged(int? nomor) {
    setState(() {
      _nomorFilter = nomor;
      _nomorController.text = nomor == null ? '' : nomor.toString();
    });
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final res = await ref
          .read(laporanServiceProvider)
          .buildRekapTabungan(_nomorController.text);
      if (!mounted) return;
      switch (res) {
        case Err<RekapTabunganModel>(:final judul, :final pesan):
          await showError(context, judul, pesan);
        case Ok<RekapTabunganModel>(:final value):
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ReportPreviewScreen(
                title: value.judul,
                pdfFileName: 'REKAP_TABUNGAN_${value.nomor}.pdf',
                buildPdf: () => buildRekapTabunganPdf(value),
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _infoBox(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFC0),
              border: Border.all(color: Colors.black38),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final allNasabah = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    NasabahRow? matched;
    for (final n in allNasabah) {
      if (n.nomor == _nomorFilter) {
        matched = n;
        break;
      }
    }
    final dropdownValue = matched?.nomor;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        // TODO(spec): FRMSISWA form caption is inside binary resource; menu label used.
        title: const Text('Laporan Transaksi Pernasabah'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: colors.bgColor.withValues(alpha: 0.92),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      NumberField(
                        controller: _nomorController,
                        focusNode: _nomorFocus,
                        textInputAction: TextInputAction.done,
                        onChanged: _onNomorChanged,
                        onSubmitted: (String _) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Nomor',
                          labelStyle: TextStyle(color: Colors.black87),
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        key: ValueKey<int?>(dropdownValue),
                        initialValue: dropdownValue,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Pilih Nasabah',
                          labelStyle: TextStyle(color: Colors.black87),
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: <DropdownMenuItem<int>>[
                          for (final n in allNasabah)
                            DropdownMenuItem<int>(
                              value: n.nomor,
                              child: Text('${n.nomor} - ${n.nama}'),
                            ),
                        ],
                        onChanged: _onDropdownChanged,
                      ),
                      const SizedBox(height: 12),
                      _infoBox('Nama', matched?.nama ?? '-'),
                      _infoBox('Kelas', matched?.kelas ?? '-'),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: LvButton(
                              caption: _loading ? 'Memproses...' : 'OK',
                              icon: Icons.check,
                              onPressed: _loading ? null : _submit,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LvButton(
                              caption: 'Cancel',
                              icon: Icons.close,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
