import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/excel_io.dart';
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
          setState(() => _saving = false);
          await showError(context, judul, pesan);
        case Ok<int>(:final value):
          setState(() {
            _lastSavedSaldo = value;
            _showingSaldoAkhir = true;
            _saving = false;
          });
          await showInfo(context, 'Sukses', 'Transaksi telah tersimpan!');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showDetail(BankRow row) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        final tokens = SiataTokens.of(ctx);
        return AlertDialog(
          title: Text(
            'Detail Transaksi Bank',
            style: SiataTypography.lg.copyWith(color: tokens.text),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _detailRow(tokens, 'NO', '${row.no}'),
                _detailRow(
                  tokens,
                  'TANGGAL',
                  fmtTgl(fromIsoDate(row.tanggal), _tglPattern),
                ),
                _detailRow(tokens, 'KODE', row.kode),
                _detailRow(tokens, 'SETOR', 'Rp ${fmtRp(row.setor)}'),
                _detailRow(tokens, 'AMBIL', 'Rp ${fmtRp(row.ambil)}'),
                _detailRow(tokens, 'SALDO', 'Rp ${fmtRp(row.saldo)}'),
              ],
            ),
          ),
          actions: <Widget>[
            SiataButton(
              label: 'Tutup',
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(SiataTokens tokens, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: SiataTypography.sm.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w600,
                fontFeatures: SiataTypography.tabularFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final rows = ref.watch(bankListProvider).value ?? <BankRow>[];
    final currentSaldo = rows.isEmpty ? 0 : rows.last.saldo;
    final displaySaldo = _showingSaldoAkhir
        ? (_lastSavedSaldo ?? currentSaldo)
        : currentSaldo;

    return AppScaffold(
      title: 'Transaksi Bank',
      subtitle: 'Operasional / Balance',
      maxBodyWidth: 840,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(SiataSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SiataBalanceCard(
                label: _showingSaldoAkhir ? 'SALDO AKHIR' : 'SALDO',
                value: fmtRp(displaySaldo),
                subtitle: '${rows.length} transaksi bank',
                icon: Icons.account_balance_outlined,
              ),
              const SizedBox(height: SiataSpacing.s3),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'TANGGAL',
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
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            initialValue: _kode,
                            isExpanded: true,
                            style: SiataTypography.sm.copyWith(
                              color: tokens.text,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'TRANSAKSI',
                              isDense: true,
                            ),
                            items: <DropdownMenuItem<String>>[
                              for (final item in bankKodeList)
                                DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                ),
                            ],
                            onChanged: _onKodeChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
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
                    const SizedBox(height: SiataSpacing.s3),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Tooltip(
                            message: 'Save',
                            child: SiataButton(
                              label: 'Simpan',
                              icon: Icons.save_outlined,
                              loading: _saving,
                              onPressed: _saving ? null : _simpan,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        Expanded(
                          child: Tooltip(
                            message: 'Eksport Ke Excel',
                            child: SiataButton(
                              label: 'Excel',
                              variant: SiataButtonVariant.secondary,
                              icon: Icons.table_view_outlined,
                              onPressed: () => ref
                                  .read(excelServiceProvider)
                                  .shareBankExcel(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    Text(
                      // TODO(spec): original FRMBANK does not show code 1 legend label; using 'Setoran' (matching KODE 'SETORAN').
                      'KODE TRANSAKSI : 1 Setoran · 2 Penarikan · 3 Bunga Bank · 4 Biaya Adm · 5 Koreksi',
                      style: SiataTypography.xs.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Riwayat Bank',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              if (rows.isEmpty)
                const SiataStateView(
                  kind: SiataEmptyKind.empty,
                  title: 'Belum ada transaksi bank.',
                )
              else
                SiataDenseTable<BankRow>(
                  onRowTap: (BankRow row, int _) => _showDetail(row),
                  columns: <SiataTableColumn<BankRow>>[
                    SiataTableColumn<BankRow>(
                      label: 'TANGGAL',
                      text: (BankRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      flex: 3,
                      minWidth: 92,
                    ),
                    SiataTableColumn<BankRow>(
                      label: 'KODE',
                      text: (BankRow r) => r.kode,
                      flex: 3,
                      minWidth: 96,
                    ),
                    SiataTableColumn<BankRow>(
                      label: 'SETOR',
                      text: (BankRow r) => fmtRp(r.setor),
                      numeric: true,
                      flex: 3,
                      minWidth: 80,
                    ),
                    SiataTableColumn<BankRow>(
                      label: 'AMBIL',
                      text: (BankRow r) => fmtRp(r.ambil),
                      numeric: true,
                      flex: 3,
                      minWidth: 80,
                    ),
                    SiataTableColumn<BankRow>(
                      label: 'SALDO',
                      text: (BankRow r) => fmtRp(r.saldo),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                  ],
                  rows: rows,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
