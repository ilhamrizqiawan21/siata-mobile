import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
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
    final colors = SiataColors.of(context);
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final items = <String>['Semua', ...kelasRows.map((KelasRow r) => r.kelas)];
    final current = items.contains(_selectedKelas) ? _selectedKelas : 'Semua';

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Rekap Saldo'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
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
                      const Text(
                        'Pilih Kelas',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: current,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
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
                      const SizedBox(height: 18),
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
