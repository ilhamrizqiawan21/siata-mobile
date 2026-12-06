import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'bank_service.dart';

class BankScreen extends ConsumerStatefulWidget {
  const BankScreen({super.key});

  @override
  ConsumerState<BankScreen> createState() => _BankScreenState();
}

class _BankScreenState extends ConsumerState<BankScreen> {
  final TextEditingController _jumlahController = TextEditingController();
  final FocusNode _jumlahFocus = FocusNode();

  DateTime _tanggal = _dateOnly(DateTime.now());
  String _kode = bankKodeList.first;
  String _tglPattern = PrintSettings.defaultTgl;
  bool _saving = false;
  bool _showingSaldoAkhir = false;
  int? _lastSavedSaldo;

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
    _jumlahController.dispose();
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

  Future<void> _onKodeChanged(String? value) async {
    if (value == null) return;
    setState(() {
      _kode = value;
      _showingSaldoAkhir = false;
      if (value != 'KOREKSI' && _jumlahController.text.contains('-')) {
        _jumlahController.text = _jumlahController.text.replaceAll('-', '');
      }
    });
    if (value == 'KOREKSI') {
      await showInfo(
        context,
        'Koreksi',
        'Untuk mengurangi transaksi gunakan tanda Negatif (-)',
      );
      if (mounted) _jumlahFocus.requestFocus();
    }
  }

  Future<void> _simpan() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final jumlah = parseRp(_jumlahController.text);
      final result = await ref
          .read(bankServiceProvider)
          .simpan(kode: _kode, jumlah: jumlah, tanggal: _tanggal);
      if (!mounted) return;
      switch (result) {
        case Err<int>(:final judul, :final pesan):
          await showError(context, judul, pesan);
        case Ok<int>(:final value):
          setState(() {
            _lastSavedSaldo = value;
            _showingSaldoAkhir = true;
          });
          await showInfo(context, 'Sukses', 'Transaksi telah tersimpan!');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final rows = ref.watch(bankListProvider).value ?? <BankRow>[];
    final currentSaldo = rows.isEmpty ? 0 : rows.last.saldo;
    final displaySaldo = _showingSaldoAkhir
        ? (_lastSavedSaldo ?? currentSaldo)
        : currentSaldo;

    final topSection = Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  _showingSaldoAkhir ? 'SALDO AKHIR' : 'SALDO',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      fmtRp(displaySaldo),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'TANGGAL',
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
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: _kode,
                  isExpanded: true,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Colors.black, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'TRANSAKSI',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: <DropdownMenuItem<String>>[
                    for (final item in bankKodeList)
                      DropdownMenuItem<String>(value: item, child: Text(item)),
                  ],
                  onChanged: _onKodeChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MoneyField(
            controller: _jumlahController,
            focusNode: _jumlahFocus,
            allowNegative: _kode == 'KOREKSI',
            labelText: 'JUMLAH Rp',
            textInputAction: TextInputAction.done,
            onChanged: (int _) {
              if (_showingSaldoAkhir) {
                setState(() => _showingSaldoAkhir = false);
              }
            },
            onSubmitted: (String _) => _simpan(),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: LvButton(
                  caption: 'Simpan',
                  icon: Icons.save,
                  tooltip: 'Save',
                  height: 40,
                  onPressed: _saving ? null : _simpan,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LvButton(
                  caption: 'Excel',
                  icon: Icons.table_view,
                  tooltip: 'Eksport Ke Excel',
                  height: 40,
                  onPressed: () => showInfo(
                    context,
                    'Excel',
                    'Ekspor Excel tersedia di fase F9.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: const Color(0xFF800000),
            child: const Text(
              // TODO(spec): original FRMBANK does not show code 1 legend label; using 'Setoran' (matching KODE 'SETORAN').
              'KODE TRANSAKSI : 1 Setoran · 2 Penarikan · 3 Bunga Bank · 4 Biaya Adm · 5 Koreksi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    final table = DataTableView<BankRow>(
      columns: <TableColumn<BankRow>>[
        TableColumn<BankRow>(
          label: 'TANGGAL',
          text: (BankRow r) => fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
          compare: (BankRow r) => r.tanggal,
          flex: 3,
          minWidth: tableColMinWidth(
            context,
            'TANGGAL',
            rows.map(
              (BankRow r) => fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
            ),
          ),
        ),
        TableColumn<BankRow>(
          label: 'KODE',
          text: (BankRow r) => r.kode,
          flex: 3,
          minWidth: tableColMinWidth(
            context,
            'KODE',
            rows.map((BankRow r) => r.kode),
          ),
        ),
        TableColumn<BankRow>(
          label: 'SETOR',
          text: (BankRow r) => fmtRp(r.setor),
          compare: (BankRow r) => r.setor,
          alignRight: true,
          flex: 3,
          minWidth: tableColMinWidth(
            context,
            'SETOR',
            rows.map((BankRow r) => fmtRp(r.setor)),
          ),
        ),
        TableColumn<BankRow>(
          label: 'AMBIL',
          text: (BankRow r) => fmtRp(r.ambil),
          compare: (BankRow r) => r.ambil,
          alignRight: true,
          flex: 3,
          minWidth: tableColMinWidth(
            context,
            'AMBIL',
            rows.map((BankRow r) => fmtRp(r.ambil)),
          ),
        ),
        TableColumn<BankRow>(
          label: 'SALDO',
          text: (BankRow r) => fmtRp(r.saldo),
          compare: (BankRow r) => r.saldo,
          alignRight: true,
          flex: 3,
          minWidth: tableColMinWidth(
            context,
            'SALDO',
            rows.map((BankRow r) => fmtRp(r.saldo)),
          ),
        ),
      ],
      rows: rows,
    );

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Transaksi Bank'),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            if (box.maxHeight >= 500) {
              return Column(
                children: <Widget>[
                  topSection,
                  Expanded(child: table),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  topSection,
                  SizedBox(height: 220, child: table),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
