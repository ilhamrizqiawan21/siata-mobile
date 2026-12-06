import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/format/terbilang.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../laporan/laporan_models.dart';
import '../laporan/laporan_service.dart';
import '../laporan/pdf/report_base.dart';
import '../laporan/pdf/voucher_reports_pdf.dart';
import 'pinjaman_service.dart';

class BayarScreen extends ConsumerStatefulWidget {
  const BayarScreen({super.key});

  @override
  ConsumerState<BayarScreen> createState() => _BayarScreenState();
}

class _BayarScreenState extends ConsumerState<BayarScreen> {
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _bayarController = TextEditingController();
  final FocusNode _kodeFocus = FocusNode();
  final FocusNode _bayarFocus = FocusNode();

  int? _kodePeminjam;
  String? _selectedNoPinjam;
  int _bayarInput = 0;
  DateTime _tanggal = _dateOnly(DateTime.now());
  String _tglPattern = PrintSettings.defaultTgl;
  bool _saving = false;
  bool _showingOverpayError = false;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    PrintSettings.load().then((PrintSettings s) {
      if (mounted) setState(() => _tglPattern = s.tgl);
    });
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _bayarController.dispose();
    _kodeFocus.dispose();
    _bayarFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _tanggal = _dateOnly(picked));
    }
  }

  void _onKodeChanged(String v) {
    final parsed = int.tryParse(v.trim());
    setState(() {
      _kodePeminjam = parsed;
      _selectedNoPinjam = null;
      _bayarController.clear();
      _bayarInput = 0;
    });
  }

  void _onDropdownBorrower(int? nomor) {
    setState(() {
      _kodePeminjam = nomor;
      _kodeController.text = nomor == null ? '' : nomor.toString();
      _selectedNoPinjam = null;
      _bayarController.clear();
      _bayarInput = 0;
    });
  }

  Future<void> _onBayarChanged(int val, PinjamanRow? selectedLoan) async {
    if (selectedLoan != null && val > selectedLoan.sisa) {
      if (_showingOverpayError) return;
      _showingOverpayError = true;
      try {
        await showError(
          context,
          'ERROR',
          'Jumlah Bayar tidak boleh lebih besar dari Sisa Pinjaman',
        );
        if (mounted) {
          _bayarController.clear();
          setState(() => _bayarInput = 0);
        }
      } finally {
        _showingOverpayError = false;
      }
      return;
    }
    setState(() => _bayarInput = val);
  }

  Future<void> _simpan(PinjamanRow? selectedLoan) async {
    if (_saving) return;
    if (selectedLoan == null) {
      await showError(context, 'ERROR', 'Data pinjaman tidak ditemukan!');
      return;
    }
    setState(() => _saving = true);
    try {
      final bayar = parseRp(_bayarController.text);
      final res = await ref
          .read(pinjamanServiceProvider)
          .bayar(noPinjam: selectedLoan.no, bayar: bayar, tanggal: _tanggal);
      if (!mounted) return;
      switch (res) {
        case Err<BayarOutcome>(:final judul, :final pesan):
          setState(() => _saving = false);
          await showError(context, judul, pesan);
        case Ok<BayarOutcome>(:final value):
          _bayarController.clear();
          setState(() {
            _bayarInput = 0;
            _saving = false;
            if (value.sisaBaru == 0) {
              _selectedNoPinjam = null;
            }
          });
          await showInfo(context, 'Sukses', 'Pembayaran tersimpan!');
          if (!mounted) return;
          final printReceipt = await showConfirm(
            context,
            'Sukses',
            'Apakah ingin cetak kwitansi?',
          );
          if (printReceipt && mounted) {
            final docRes = await ref
                .read(laporanServiceProvider)
                .buildKwitansi(value.noBayar);
            if (!mounted) return;
            switch (docRes) {
              case Err<KwitansiModel>(:final judul, :final pesan):
                await showError(context, judul, pesan);
              case Ok<KwitansiModel>(value: final model):
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => ReportPreviewScreen(
                      title: model.judul,
                      pdfFileName: 'Kwitansi_${model.nomor}.pdf',
                      buildPdf: () => buildKwitansiPdf(model),
                    ),
                  ),
                );
            }
          }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _nextNoBayar(List<PembayaranRow> all) {
    var maxVal = 0;
    for (final row in all) {
      if (row.no.startsWith('B-')) {
        final n = int.tryParse(row.no.substring(2));
        if (n != null && n > maxVal) maxVal = n;
      }
    }
    return PinjamanService.formatNo('B', maxVal + 1);
  }

  Widget _readOnlyRow(
    SiataTokens tokens,
    String label,
    String value, {
    bool tabular = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: <Widget>[
        SizedBox(
          width: 152,
          child: Text(
            label,
            style: SiataTypography.xs.copyWith(color: tokens.textMuted),
          ),
        ),
        const SizedBox(width: SiataSpacing.s2),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: SiataTypography.sm.copyWith(
              color: tokens.text,
              fontWeight: FontWeight.w600,
              fontFeatures: tabular ? SiataTypography.tabularFeatures : null,
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final colors = SiataColors.of(context);
    final borrowers = ref.watch(peminjamListProvider).value ?? <PeminjamRow>[];
    final allLoans = ref.watch(pinjamanListProvider).value ?? <PinjamanRow>[];
    final allPayments =
        ref.watch(pembayaranListProvider).value ?? <PembayaranRow>[];

    PeminjamRow? borrower;
    for (final b in borrowers) {
      if (b.nomor == _kodePeminjam) {
        borrower = b;
        break;
      }
    }

    final unpaidLoans = borrower == null
        ? <PinjamanRow>[]
        : allLoans
              .where(
                (PinjamanRow r) =>
                    r.kodePeminjam == borrower!.nomor && r.sisa > 0,
              )
              .toList();

    PinjamanRow? selectedLoan;
    if (_selectedNoPinjam != null) {
      for (final loan in unpaidLoans) {
        if (loan.no == _selectedNoPinjam) {
          selectedLoan = loan;
          break;
        }
      }
    }
    selectedLoan ??= unpaidLoans.isEmpty ? null : unpaidLoans.first;

    final validBayar =
        (selectedLoan != null &&
            _bayarInput > 0 &&
            _bayarInput <= selectedLoan.sisa)
        ? _bayarInput
        : 0;
    final loanBayarIni = (selectedLoan?.setoran ?? 0) + validBayar;
    final loanSisaIni = ((selectedLoan?.sisa ?? 0) - validBayar).clamp(
      0,
      1 << 60,
    );

    final totalPinjam = borrower?.total ?? 0;
    final liveTotalBayar = (borrower?.bayar ?? 0) + validBayar;
    final liveTotalSisa = ((borrower?.sisa ?? 0) - validBayar).clamp(
      0,
      1 << 60,
    );

    final String liveStatus;
    if (borrower == null) {
      liveStatus = '-';
    } else if (selectedLoan != null) {
      liveStatus = loanSisaIni == 0 ? 'LUNAS' : 'BELUM LUNAS';
    } else {
      liveStatus = borrower.sisa == 0 ? 'LUNAS' : 'BELUM LUNAS';
    }

    final payments = borrower == null
        ? <PembayaranRow>[]
        : allPayments
              .where((PembayaranRow r) => r.kode == borrower!.nomor)
              .toList();
    final nextNo = _nextNoBayar(allPayments);

    return AppScaffold(
      title: 'Pembayaran Pinjaman',
      subtitle: 'Operasional / Pinjaman',
      maxBodyWidth: 840,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(SiataSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Informasi Peminjam',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: NumberField(
                            controller: _kodeController,
                            focusNode: _kodeFocus,
                            textInputAction: TextInputAction.next,
                            onChanged: _onKodeChanged,
                            onSubmitted: (String _) =>
                                _bayarFocus.requestFocus(),
                            decoration: const InputDecoration(
                              labelText: 'Nomor Peminjam',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<int>(
                            key: ValueKey<int?>(borrower?.nomor),
                            initialValue: borrower?.nomor,
                            isExpanded: true,
                            style: SiataTypography.sm.copyWith(
                              color: tokens.text,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Nama Peminjam',
                              isDense: true,
                            ),
                            items: <DropdownMenuItem<int>>[
                              for (final b in borrowers)
                                DropdownMenuItem<int>(
                                  value: b.nomor,
                                  child: Text('${b.nomor} - ${b.nama}'),
                                ),
                            ],
                            onChanged: _onDropdownBorrower,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    _readOnlyRow(
                      tokens,
                      'Nama Peminjam',
                      borrower?.nama ?? '-',
                    ),
                    _readOnlyRow(tokens, 'Jabatan', borrower?.jabatan ?? '-'),
                    _readOnlyRow(tokens, 'Alamat', borrower?.alamat ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Informasi Pinjaman',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _readOnlyRow(
                      tokens,
                      'Total Pinjaman',
                      fmtRp(totalPinjam),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Pinjaman sudah dibayar',
                      fmtRp(liveTotalBayar),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Sisa Pinjaman',
                      fmtRp(liveTotalSisa),
                      tabular: true,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Status Pinjaman',
                            style: SiataTypography.xs.copyWith(
                              color: tokens.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        borrower == null
                            ? Text(
                                liveStatus,
                                style: SiataTypography.sm.copyWith(
                                  color: tokens.textMuted,
                                ),
                              )
                            : SiataStatusChip(
                                label: liveStatus,
                                tone: liveStatus == 'LUNAS'
                                    ? SiataStatusTone.success
                                    : SiataStatusTone.warning,
                              ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Pinjaman Yang Di Bayar',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: ValueKey<String>(
                        '${borrower?.nomor}-${selectedLoan?.no}-${unpaidLoans.length}',
                      ),
                      initialValue: selectedLoan?.no,
                      isExpanded: true,
                      style: SiataTypography.sm.copyWith(color: tokens.text),
                      decoration: const InputDecoration(
                        labelText: 'No Transaksi',
                        isDense: true,
                      ),
                      items: <DropdownMenuItem<String>>[
                        for (final loan in unpaidLoans)
                          DropdownMenuItem<String>(
                            value: loan.no,
                            child: Text(
                              '${loan.no} (Sisa Rp ${fmtRp(loan.sisa)})',
                            ),
                          ),
                      ],
                      onChanged: (String? v) => setState(() {
                        _selectedNoPinjam = v;
                        _bayarController.clear();
                        _bayarInput = 0;
                      }),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    _readOnlyRow(
                      tokens,
                      'Tanggal Pinjaman',
                      selectedLoan == null
                          ? '-'
                          : fmtTgl(
                              fromIsoDate(selectedLoan.tanggal),
                              _tglPattern,
                            ),
                    ),
                    _readOnlyRow(
                      tokens,
                      'Jumlah Pinjaman',
                      fmtRp(selectedLoan?.pinjaman ?? 0),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Sudah dibayar',
                      fmtRp(loanBayarIni),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Sisa Pinjaman ',
                      fmtRp(loanSisaIni),
                      tabular: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Bayar Pinjaman',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _readOnlyRow(tokens, 'No Bayar', nextNo),
                    const SizedBox(height: SiataSpacing.s2),
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Tanggal Bayar',
                          isDense: true,
                          suffixIcon: Icon(
                            Icons.calendar_month_outlined,
                            color: tokens.primary,
                            size: 18,
                          ),
                        ),
                        child: Text(
                          fmtTgl(_tanggal, _tglPattern),
                          style: SiataTypography.sm.copyWith(
                            color: tokens.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    MoneyField(
                      controller: _bayarController,
                      focusNode: _bayarFocus,
                      enabled: selectedLoan != null,
                      labelText: 'Bayar',
                      textInputAction: TextInputAction.done,
                      onChanged: (int v) => _onBayarChanged(v, selectedLoan),
                      onSubmitted: (String _) => _simpan(selectedLoan),
                    ),
                    if (validBayar > 0) ...<Widget>[
                      const SizedBox(height: SiataSpacing.s2),
                      Text(
                        terbilangRupiah(validBayar),
                        style: SiataTypography.xs.copyWith(
                          color: colors.onSurface,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: SiataSpacing.s4),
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
                            label: 'Save',
                            icon: Icons.save_outlined,
                            loading: _saving,
                            onPressed: _saving
                                ? null
                                : () => _simpan(selectedLoan),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Histori Pembayaran',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              if (payments.isEmpty)
                const SiataStateView(
                  kind: SiataEmptyKind.empty,
                  title: 'Belum ada histori pembayaran.',
                )
              else
                SiataDenseTable<PembayaranRow>(
                  columns: <SiataTableColumn<PembayaranRow>>[
                    SiataTableColumn<PembayaranRow>(
                      label: 'NO',
                      text: (PembayaranRow r) => r.no,
                      flex: 2,
                      minWidth: 68,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'TANGGAL',
                      text: (PembayaranRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      flex: 3,
                      minWidth: 92,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'NOTRANS',
                      text: (PembayaranRow r) => r.noTrans,
                      flex: 2,
                      minWidth: 72,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'PINJAMAN',
                      text: (PembayaranRow r) => fmtRp(r.pinjaman),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'SETORAN',
                      text: (PembayaranRow r) => fmtRp(r.setoran),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'SISA',
                      text: (PembayaranRow r) => fmtRp(r.sisa),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PembayaranRow>(
                      label: 'KETERANGAN',
                      text: (PembayaranRow r) => r.keterangan,
                      flex: 3,
                      minWidth: 96,
                    ),
                  ],
                  rows: payments,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
