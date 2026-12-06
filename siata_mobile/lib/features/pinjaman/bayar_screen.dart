import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/format/terbilang.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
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
          await showError(context, judul, pesan);
        case Ok<BayarOutcome>(:final value):
          _bayarController.clear();
          setState(() {
            _bayarInput = 0;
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

  Widget _sectionBanner(String title) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    color: const Color(0xFF800000),
    child: Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    ),
  );

  Widget _readOnlyRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: <Widget>[
        SizedBox(
          width: 152,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                    r.kodePeminjam == borrower!.nomor &&
                    r.keterangan == 'BELUM LUNAS' &&
                    r.sisa > 0,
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
    selectedLoan ??= unpaidLoans.isNotEmpty ? unpaidLoans.first : null;

    final validBayar =
        selectedLoan != null &&
            _bayarInput > 0 &&
            _bayarInput <= selectedLoan.sisa
        ? _bayarInput
        : 0;

    final loanBayarIni = (selectedLoan?.setoran ?? 0) + validBayar;
    final loanSisaIni = (selectedLoan?.sisa ?? 0) - validBayar;

    final totalPinjam = borrower?.total ?? 0;
    final liveTotalBayar = (borrower?.bayar ?? 0) + validBayar;
    final liveTotalSisa = (borrower?.sisa ?? 0) - validBayar;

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

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Pembayaran Pinjaman'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _sectionBanner('Informasi Peminjam'),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: NumberField(
                      controller: _kodeController,
                      focusNode: _kodeFocus,
                      textInputAction: TextInputAction.next,
                      onChanged: _onKodeChanged,
                      onSubmitted: (String _) => _bayarFocus.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Nomor Peminjam',
                        labelStyle: TextStyle(color: Colors.black87),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<int>(
                      key: ValueKey<int?>(borrower?.nomor),
                      initialValue: borrower?.nomor,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Colors.black, fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'Nama Peminjam',
                        labelStyle: TextStyle(color: Colors.black87),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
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
              const SizedBox(height: 8),
              _readOnlyRow('Nama Peminjam', borrower?.nama ?? '-'),
              _readOnlyRow('Jabatan', borrower?.jabatan ?? '-'),
              _readOnlyRow('Alamat', borrower?.alamat ?? '-'),
              const SizedBox(height: 6),
              _sectionBanner('Informasi Pinjaman'),
              const SizedBox(height: 8),
              _readOnlyRow('Total Pinjaman', fmtRp(totalPinjam)),
              _readOnlyRow('Pinjaman sudah dibayar', fmtRp(liveTotalBayar)),
              _readOnlyRow('Sisa Pinjaman', fmtRp(liveTotalSisa)),
              _readOnlyRow('Status Pinjaman', liveStatus),
              const SizedBox(height: 6),
              _sectionBanner('Pinjaman Yang Di Bayar'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey<String>(
                  '${borrower?.nomor}-${selectedLoan?.no}-${unpaidLoans.length}',
                ),
                initialValue: selectedLoan?.no,
                isExpanded: true,
                dropdownColor: Colors.white,
                style: const TextStyle(color: Colors.black, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'No Transaksi',
                  labelStyle: TextStyle(color: Colors.black87),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: <DropdownMenuItem<String>>[
                  for (final loan in unpaidLoans)
                    DropdownMenuItem<String>(
                      value: loan.no,
                      child: Text('${loan.no} (Sisa Rp ${fmtRp(loan.sisa)})'),
                    ),
                ],
                onChanged: (String? v) => setState(() {
                  _selectedNoPinjam = v;
                  _bayarController.clear();
                  _bayarInput = 0;
                }),
              ),
              const SizedBox(height: 8),
              _readOnlyRow(
                'Tanggal Pinjaman',
                selectedLoan == null
                    ? '-'
                    : fmtTgl(fromIsoDate(selectedLoan.tanggal), _tglPattern),
              ),
              _readOnlyRow(
                'Jumlah Pinjaman',
                fmtRp(selectedLoan?.pinjaman ?? 0),
              ),
              _readOnlyRow('Sudah dibayar', fmtRp(loanBayarIni)),
              _readOnlyRow('Sisa Pinjaman ', fmtRp(loanSisaIni)),
              const SizedBox(height: 6),
              _sectionBanner('Bayar Pinjaman'),
              const SizedBox(height: 8),
              _readOnlyRow('No Bayar', nextNo),
              const SizedBox(height: 4),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Bayar',
                    labelStyle: TextStyle(color: Colors.black87),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: Icon(
                      Icons.calendar_month,
                      color: Colors.black,
                      size: 18,
                    ),
                  ),
                  child: Text(
                    fmtTgl(_tanggal, _tglPattern),
                    style: const TextStyle(color: Colors.black, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
                const SizedBox(height: 4),
                Text(
                  terbilangRupiah(validBayar),
                  style: TextStyle(
                    color: colors.foreColor,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: LvButton(
                      caption: 'Save',
                      icon: Icons.save,
                      height: 40,
                      onPressed: _saving ? null : () => _simpan(selectedLoan),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LvButton(
                      caption: 'Close',
                      icon: Icons.close,
                      height: 40,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _sectionBanner('Histori Pembayaran'),
              SizedBox(
                height: 220,
                child: DataTableView<PembayaranRow>(
                  columns: <TableColumn<PembayaranRow>>[
                    TableColumn<PembayaranRow>(
                      label: 'NO',
                      text: (PembayaranRow r) => r.no,
                      flex: 2,
                      minWidth: tableColMinWidth(
                        context,
                        'NO',
                        payments.map((PembayaranRow r) => r.no),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'TANGGAL',
                      text: (PembayaranRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      compare: (PembayaranRow r) => r.tanggal,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'TANGGAL',
                        payments.map(
                          (PembayaranRow r) =>
                              fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                        ),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'NOTRANS',
                      text: (PembayaranRow r) => r.noTrans,
                      flex: 2,
                      minWidth: tableColMinWidth(
                        context,
                        'NOTRANS',
                        payments.map((PembayaranRow r) => r.noTrans),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'PINJAMAN',
                      text: (PembayaranRow r) => fmtRp(r.pinjaman),
                      compare: (PembayaranRow r) => r.pinjaman,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'PINJAMAN',
                        payments.map((PembayaranRow r) => fmtRp(r.pinjaman)),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'SETORAN',
                      text: (PembayaranRow r) => fmtRp(r.setoran),
                      compare: (PembayaranRow r) => r.setoran,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'SETORAN',
                        payments.map((PembayaranRow r) => fmtRp(r.setoran)),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'SISA',
                      text: (PembayaranRow r) => fmtRp(r.sisa),
                      compare: (PembayaranRow r) => r.sisa,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'SISA',
                        payments.map((PembayaranRow r) => fmtRp(r.sisa)),
                      ),
                    ),
                    TableColumn<PembayaranRow>(
                      label: 'KETERANGAN',
                      text: (PembayaranRow r) => r.keterangan,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'KETERANGAN',
                        payments.map((PembayaranRow r) => r.keterangan),
                      ),
                    ),
                  ],
                  rows: payments,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
