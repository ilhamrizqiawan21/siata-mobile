import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../nasabah/nasabah_service.dart';
import 'laporan_service.dart';
import 'pdf/report_base.dart';
import 'pdf/tabungan_reports_pdf.dart';

class RekapKelasScreen extends ConsumerStatefulWidget {
  const RekapKelasScreen({super.key});

  @override
  ConsumerState<RekapKelasScreen> createState() => _RekapKelasScreenState();
}

class _RekapKelasScreenState extends ConsumerState<RekapKelasScreen> {
  String _selectedKelas = 'Semua';
  bool _loading = false;

  Future<void> _submit() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final model = await ref
          .read(laporanServiceProvider)
          .buildRekapKelas(_selectedKelas);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => ReportPreviewScreen(
            title: model.judul,
            pdfFileName: 'REKAPKELAS.pdf',
            buildPdf: () => buildRekapKelasPdf(model),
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
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final items = <String>['Semua', ...kelasRows.map((KelasRow r) => r.kelas)];
    final current = items.contains(_selectedKelas) ? _selectedKelas : 'Semua';

    return AppScaffold(
      title: 'Rekap Saldo',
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
                    'Pilih Kelas',
                    style: SiataTypography.base.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  DropdownButtonFormField<String>(
                    initialValue: current,
                    isExpanded: true,
                    style: SiataTypography.sm.copyWith(color: tokens.text),
                    decoration: const InputDecoration(
                      labelText: 'Kelas',
                      isDense: true,
                    ),
                    items: <DropdownMenuItem<String>>[
                      for (final k in items)
                        DropdownMenuItem<String>(value: k, child: Text(k)),
                    ],
                    onChanged: (String? val) {
                      if (val != null) {
                        setState(() => _selectedKelas = val);
                      }
                    },
                  ),
                  const SizedBox(height: SiataSpacing.s5),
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
