import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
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
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Lap. Pinjaman'),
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
                        'Tampilkan Pinjaman',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<LapPinjamanFilter>(
                        initialValue: _filter,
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
                              caption: 'Close',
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
