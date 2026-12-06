import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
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
    required SiataTokens tokens,
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          suffixIcon: Icon(
            Icons.calendar_month_outlined,
            color: tokens.primary,
            size: 18,
          ),
        ),
        child: Text(
          fmtTgl(value, _tglPattern),
          style: SiataTypography.sm.copyWith(color: tokens.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final kelasItems = <String>[
      'Semua',
      ...kelasRows.map((KelasRow r) => r.kelas),
    ];
    final currentKelas = kelasItems.contains(_selectedKelas)
        ? _selectedKelas
        : 'Semua';

    return AppScaffold(
      title: widget.jenis.caption,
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
                  Text(
                    'Filter',
                    style: SiataTypography.base.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  _dateField(
                    tokens: tokens,
                    label: 'Tanggal Awal',
                    value: _startDate,
                    onTap: () => _pickDate(isStart: true),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  _dateField(
                    tokens: tokens,
                    label: 'Tanggal Akhir',
                    value: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                  if (widget.jenis == LaporanJenis.harian) ...<Widget>[
                    const SizedBox(height: SiataSpacing.s3),
                    DropdownButtonFormField<String>(
                      initialValue: currentKelas,
                      isExpanded: true,
                      style: SiataTypography.sm.copyWith(color: tokens.text),
                      decoration: const InputDecoration(
                        labelText: 'Kelas',
                        isDense: true,
                      ),
                      items: <DropdownMenuItem<String>>[
                        for (final k in kelasItems)
                          DropdownMenuItem<String>(value: k, child: Text(k)),
                      ],
                      onChanged: (String? val) {
                        if (val != null) {
                          setState(() => _selectedKelas = val);
                        }
                      },
                    ),
                  ],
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
                          label: _loading ? 'Memproses...' : 'Print',
                          icon: Icons.print_outlined,
                          loading: _loading,
                          onPressed: _loading ? null : _printReport,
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
