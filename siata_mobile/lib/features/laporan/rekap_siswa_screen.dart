import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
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
          setState(() => _loading = false);
          await showError(context, judul, pesan);
        case Ok<RekapTabunganModel>(:final value):
          setState(() => _loading = false);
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

  Widget _infoBox(SiataTokens tokens, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: SiataTypography.xs.copyWith(color: tokens.textMuted),
          ),
        ),
        const SizedBox(width: SiataSpacing.s2),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.cardSubtle,
              border: Border.all(color: tokens.border),
              borderRadius: BorderRadius.circular(SiataRadius.control),
            ),
            child: Text(
              value,
              style: SiataTypography.sm.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final allNasabah = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    NasabahRow? matched;
    for (final n in allNasabah) {
      if (n.nomor == _nomorFilter) {
        matched = n;
        break;
      }
    }
    final dropdownValue = matched?.nomor;

    // TODO(spec): FRMSISWA form caption is inside binary resource; menu label used.
    return AppScaffold(
      title: 'Laporan Transaksi Pernasabah',
      subtitle: 'Operasional / Laporan',
      maxBodyWidth: 480,
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
            child: SiataSectionCard(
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
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  DropdownButtonFormField<int>(
                    key: ValueKey<int?>(dropdownValue),
                    initialValue: dropdownValue,
                    isExpanded: true,
                    style: SiataTypography.sm.copyWith(color: tokens.text),
                    decoration: const InputDecoration(
                      labelText: 'Pilih Nasabah',
                      isDense: true,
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
                  const SizedBox(height: SiataSpacing.s3),
                  _infoBox(tokens, 'Nama', matched?.nama ?? '-'),
                  _infoBox(tokens, 'Kelas', matched?.kelas ?? '-'),
                  const SizedBox(height: SiataSpacing.s4),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SiataButton(
                          label: 'Cancel',
                          variant: SiataButtonVariant.secondary,
                          icon: Icons.close_rounded,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: SiataSpacing.s3),
                      Expanded(
                        child: SiataButton(
                          label: _loading ? 'Memproses...' : 'OK',
                          icon: Icons.check_rounded,
                          loading: _loading,
                          onPressed: _loading ? null : _submit,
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
    );
  }
}
