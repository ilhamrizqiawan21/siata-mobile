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

class PinjamanScreen extends ConsumerStatefulWidget {
  const PinjamanScreen({super.key});

  @override
  ConsumerState<PinjamanScreen> createState() => _PinjamanScreenState();
}

class _PinjamanScreenState extends ConsumerState<PinjamanScreen> {
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final FocusNode _kodeFocus = FocusNode();
  final FocusNode _jumlahFocus = FocusNode();

  int? _kodePeminjam;
  int _jumlahInput = 0;
  DateTime _tanggal = _dateOnly(DateTime.now());
  String _tglPattern = PrintSettings.defaultTgl;
  bool _saving = false;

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
    _jumlahController.dispose();
    _kodeFocus.dispose();
    _jumlahFocus.dispose();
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

  void _selectByKodeText(String value) {
    final parsed = int.tryParse(value.trim());
    setState(() => _kodePeminjam = parsed);
  }

  void _selectByDropdown(int? nomor) {
    setState(() {
      _kodePeminjam = nomor;
      _kodeController.text = nomor == null ? '' : nomor.toString();
    });
  }

  Future<void> _simpan() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final jumlah = parseRp(_jumlahController.text);
      final res = await ref
          .read(pinjamanServiceProvider)
          .pinjam(
            kodePeminjam: _kodePeminjam,
            jumlah: jumlah,
            tanggal: _tanggal,
          );
      if (!mounted) return;
      switch (res) {
        case Err<String>(:final judul, :final pesan):
          await showError(context, judul, pesan);
        case Ok<String>(:final value):
          _jumlahController.clear();
          setState(() => _jumlahInput = 0);
          await showInfo(context, 'Pinjaman', 'Pinjaman tersimpan !');
          if (!mounted) return;
          final printDoc = await showConfirm(
            context,
            'Pinjaman',
            'Apakah ingin cetak Bukti Pinjaman?',
          );
          if (printDoc && mounted) {
            final docRes = await ref
                .read(laporanServiceProvider)
                .buildBuktiPinjaman(value);
            if (!mounted) return;
            switch (docRes) {
              case Err<BuktiPinjamanModel>(:final judul, :final pesan):
                await showError(context, judul, pesan);
              case Ok<BuktiPinjamanModel>(value: final model):
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => ReportPreviewScreen(
                      title: model.judul,
                      pdfFileName: 'Bukti_Pinjaman_${model.nomor}.pdf',
                      buildPdf: () => buildBuktiPinjamanPdf(model),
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

  String _nextNo(List<PinjamanRow> allLoans) {
    var maxVal = 0;
    for (final row in allLoans) {
      if (row.no.startsWith('P-')) {
        final n = int.tryParse(row.no.substring(2));
        if (n != null && n > maxVal) maxVal = n;
      }
    }
    return PinjamanService.formatNo('P', maxVal + 1);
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
          width: 148,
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

    PeminjamRow? selected;
    for (final b in borrowers) {
      if (b.nomor == _kodePeminjam) {
        selected = b;
        break;
      }
    }

    final history = selected == null
        ? <PinjamanRow>[]
        : allLoans
              .where((PinjamanRow r) => r.kodePeminjam == selected!.nomor)
              .toList();
    final statusText = selected == null
        ? '-'
        : (selected.sisa == 0 ? 'LUNAS' : 'BELUM LUNAS');
    final nextNo = _nextNo(allLoans);

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Transaksi Pinjaman'),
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
                      onChanged: _selectByKodeText,
                      onSubmitted: (String _) => _jumlahFocus.requestFocus(),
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
                      key: ValueKey<int?>(selected?.nomor),
                      initialValue: selected?.nomor,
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
                      onChanged: _selectByDropdown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _readOnlyRow('Nama Peminjam', selected?.nama ?? '-'),
              _readOnlyRow('Jabatan', selected?.jabatan ?? '-'),
              _readOnlyRow('Alamat', selected?.alamat ?? '-'),
              const SizedBox(height: 6),
              _sectionBanner('Informasi Total Pinjaman'),
              const SizedBox(height: 8),
              _readOnlyRow('Total Pinjaman', fmtRp(selected?.total ?? 0)),
              _readOnlyRow(
                'Pinjaman sudah dibayar',
                fmtRp(selected?.bayar ?? 0),
              ),
              _readOnlyRow('Sisa Pinjaman', fmtRp(selected?.sisa ?? 0)),
              _readOnlyRow('Status Pinjaman', statusText),
              const SizedBox(height: 6),
              _sectionBanner('Detail Pinjaman'),
              const SizedBox(height: 8),
              _readOnlyRow('Nomor Transaksi', nextNo),
              const SizedBox(height: 4),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Pinjaman',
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
                controller: _jumlahController,
                focusNode: _jumlahFocus,
                labelText: 'Besar Pinjaman',
                textInputAction: TextInputAction.done,
                onChanged: (int v) => setState(() => _jumlahInput = v),
                onSubmitted: (String _) => _simpan(),
              ),
              if (_jumlahInput > 0) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  terbilangRupiah(_jumlahInput),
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
                      caption: 'Simpan',
                      icon: Icons.save,
                      height: 40,
                      onPressed: _saving ? null : _simpan,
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
              _sectionBanner('Histori Pinjaman'),
              SizedBox(
                height: 220,
                child: DataTableView<PinjamanRow>(
                  columns: <TableColumn<PinjamanRow>>[
                    TableColumn<PinjamanRow>(
                      label: 'NO',
                      text: (PinjamanRow r) => r.no,
                      flex: 2,
                      minWidth: tableColMinWidth(
                        context,
                        'NO',
                        history.map((PinjamanRow r) => r.no),
                      ),
                    ),
                    TableColumn<PinjamanRow>(
                      label: 'TANGGAL',
                      text: (PinjamanRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      compare: (PinjamanRow r) => r.tanggal,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'TANGGAL',
                        history.map(
                          (PinjamanRow r) =>
                              fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                        ),
                      ),
                    ),
                    TableColumn<PinjamanRow>(
                      label: 'PINJAMAN',
                      text: (PinjamanRow r) => fmtRp(r.pinjaman),
                      compare: (PinjamanRow r) => r.pinjaman,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'PINJAMAN',
                        history.map((PinjamanRow r) => fmtRp(r.pinjaman)),
                      ),
                    ),
                    TableColumn<PinjamanRow>(
                      label: 'SETORAN',
                      text: (PinjamanRow r) => fmtRp(r.setoran),
                      compare: (PinjamanRow r) => r.setoran,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'SETORAN',
                        history.map((PinjamanRow r) => fmtRp(r.setoran)),
                      ),
                    ),
                    TableColumn<PinjamanRow>(
                      label: 'SISA',
                      text: (PinjamanRow r) => fmtRp(r.sisa),
                      compare: (PinjamanRow r) => r.sisa,
                      alignRight: true,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'SISA',
                        history.map((PinjamanRow r) => fmtRp(r.sisa)),
                      ),
                    ),
                    TableColumn<PinjamanRow>(
                      label: 'KETERANGAN',
                      text: (PinjamanRow r) => r.keterangan,
                      flex: 3,
                      minWidth: tableColMinWidth(
                        context,
                        'KETERANGAN',
                        history.map((PinjamanRow r) => r.keterangan),
                      ),
                    ),
                  ],
                  rows: history,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
