import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../nasabah/nasabah_service.dart';
import 'laporan_service.dart';
import 'pdf/bank_bayar_reports_pdf.dart';
import 'pdf/report_base.dart';
import 'pdf/tabungan_reports_pdf.dart';

enum LaporanJenis {
  harian('Laporan Transaksi'),
  bank('Laporan Bank'),
  bayar('Laporan Pembayaran');

  const LaporanJenis(this.caption);

  final String caption;
}

class LaporanScreen extends ConsumerStatefulWidget {
  const LaporanScreen({super.key, this.jenis = LaporanJenis.harian});

  final LaporanJenis jenis;

  @override
  ConsumerState<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends ConsumerState<LaporanScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  String _selectedKelas = 'Semua';
  String _tglPattern = PrintSettings.defaultTgl;
  bool _loading = false;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    final now = _dateOnly(DateTime.now());
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = now;
    PrintSettings.load().then((PrintSettings s) {
      if (mounted) setState(() => _tglPattern = s.tgl);
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    final d = _dateOnly(picked);
    setState(() {
      if (isStart) {
        _startDate = d;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
      } else {
        _endDate = d;
        if (_startDate.isAfter(_endDate)) _startDate = _endDate;
      }
    });
  }

  Future<void> _printReport() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final svc = ref.read(laporanServiceProvider);
      switch (widget.jenis) {
        case LaporanJenis.harian:
          final model = await svc.buildLapTrans(
            startDate: _startDate,
            endDate: _endDate,
            kelasFilter: _selectedKelas,
          );
          if (!mounted) return;
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ReportPreviewScreen(
                title: model.judul,
                pdfFileName: 'LAPTRANS.pdf',
                buildPdf: () => buildLapTransPdf(model),
              ),
            ),
          );
        case LaporanJenis.bank:
          final model = await svc.buildLapBank(
            startDate: _startDate,
            endDate: _endDate,
          );
          if (!mounted) return;
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ReportPreviewScreen(
                title: model.judul,
                pdfFileName: 'LAPBANK.pdf',
                buildPdf: () => buildLapBankPdf(model),
              ),
            ),
          );
        case LaporanJenis.bayar:
          final model = await svc.buildLapBayar(
            startDate: _startDate,
            endDate: _endDate,
          );
          if (!mounted) return;
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ReportPreviewScreen(
                title: model.judul,
                pdfFileName: 'LAPBAYAR.pdf',
                buildPdf: () => buildLapBayarPdf(model),
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _dateField({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black87),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          suffixIcon: const Icon(
            Icons.calendar_month,
            color: Colors.black,
            size: 18,
          ),
        ),
        child: Text(
          fmtTgl(value, _tglPattern),
          style: const TextStyle(color: Colors.black, fontSize: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final kelasItems = <String>[
      'Semua',
      ...kelasRows.map((KelasRow r) => r.kelas),
    ];
    final currentKelas = kelasItems.contains(_selectedKelas)
        ? _selectedKelas
        : 'Semua';

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: Text(widget.jenis.caption),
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
                      const Text(
                        'Filter',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _dateField(
                        label: 'Tanggal Awal',
                        value: _startDate,
                        onTap: () => _pickDate(isStart: true),
                      ),
                      const SizedBox(height: 12),
                      _dateField(
                        label: 'Tanggal Akhir',
                        value: _endDate,
                        onTap: () => _pickDate(isStart: false),
                      ),
                      if (widget.jenis == LaporanJenis.harian) ...<Widget>[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: currentKelas,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Kelas',
                            labelStyle: TextStyle(color: Colors.black87),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: <DropdownMenuItem<String>>[
                            for (final k in kelasItems)
                              DropdownMenuItem<String>(
                                value: k,
                                child: Text(k),
                              ),
                          ],
                          onChanged: (String? val) {
                            if (val != null) {
                              setState(() => _selectedKelas = val);
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: LvButton(
                              caption: _loading ? 'Memproses...' : 'Print',
                              icon: Icons.print,
                              onPressed: _loading ? null : _printReport,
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
