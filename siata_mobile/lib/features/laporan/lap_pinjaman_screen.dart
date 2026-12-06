import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import 'laporan_models.dart';
import 'laporan_service.dart';
import 'pdf/bank_bayar_reports_pdf.dart';
import 'pdf/report_base.dart';

class LapPinjamanScreen extends ConsumerStatefulWidget {
  const LapPinjamanScreen({super.key});

  @override
  ConsumerState<LapPinjamanScreen> createState() => _LapPinjamanScreenState();
}

class _LapPinjamanScreenState extends ConsumerState<LapPinjamanScreen> {
  LapPinjamanFilter _filter = LapPinjamanFilter.semua;
  bool _loading = false;

  Future<void> _submit() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final model = await ref
          .read(laporanServiceProvider)
          .buildLapPinjaman(_filter);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => ReportPreviewScreen(
            title: model.judul,
            pdfFileName: 'LAPPINJAMAN.pdf',
            buildPdf: () => buildLapPinjamanPdf(model),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'Lap. Pinjaman',
      subtitle: 'Operasional / Laporan',
      maxBodyWidth: 440,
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
                  Text(
                    'Tampilkan Pinjaman',
                    style: SiataTypography.base.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  DropdownButtonFormField<LapPinjamanFilter>(
                    initialValue: _filter,
                    isExpanded: true,
                    style: SiataTypography.sm.copyWith(color: tokens.text),
                    decoration: const InputDecoration(
                      labelText: 'Tampilkan',
                      isDense: true,
                    ),
                    items: <DropdownMenuItem<LapPinjamanFilter>>[
                      for (final f in LapPinjamanFilter.values)
                        DropdownMenuItem<LapPinjamanFilter>(
                          value: f,
                          child: Text(f.label),
                        ),
                    ],
                    onChanged: (LapPinjamanFilter? val) {
                      if (val != null) {
                        setState(() => _filter = val);
                      }
                    },
                  ),
                  const SizedBox(height: SiataSpacing.s5),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SiataButton(
                          label: 'Close',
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
