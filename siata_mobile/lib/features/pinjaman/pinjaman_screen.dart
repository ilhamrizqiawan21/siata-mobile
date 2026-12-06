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
          setState(() => _saving = false);
          await showError(context, judul, pesan);
        case Ok<String>(:final value):
          _jumlahController.clear();
          setState(() {
            _jumlahInput = 0;
            _saving = false;
          });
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
          width: 148,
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

    return AppScaffold(
      title: 'Transaksi Pinjaman',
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
                            onChanged: _selectByKodeText,
                            onSubmitted: (String _) =>
                                _jumlahFocus.requestFocus(),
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
                            key: ValueKey<int?>(selected?.nomor),
                            initialValue: selected?.nomor,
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
                            onChanged: _selectByDropdown,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    _readOnlyRow(
                      tokens,
                      'Nama Peminjam',
                      selected?.nama ?? '-',
                    ),
                    _readOnlyRow(tokens, 'Jabatan', selected?.jabatan ?? '-'),
                    _readOnlyRow(tokens, 'Alamat', selected?.alamat ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Informasi Total Pinjaman',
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
                      fmtRp(selected?.total ?? 0),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Pinjaman sudah dibayar',
                      fmtRp(selected?.bayar ?? 0),
                      tabular: true,
                    ),
                    _readOnlyRow(
                      tokens,
                      'Sisa Pinjaman',
                      fmtRp(selected?.sisa ?? 0),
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
                        selected == null
                            ? Text(
                                statusText,
                                style: SiataTypography.sm.copyWith(
                                  color: tokens.textMuted,
                                ),
                              )
                            : SiataStatusChip(
                                label: statusText,
                                tone: selected.sisa == 0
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
                'Detail Pinjaman',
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
                    _readOnlyRow(tokens, 'Nomor Transaksi', nextNo),
                    const SizedBox(height: SiataSpacing.s2),
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Tanggal Pinjaman',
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
                      controller: _jumlahController,
                      focusNode: _jumlahFocus,
                      labelText: 'Besar Pinjaman',
                      textInputAction: TextInputAction.done,
                      onChanged: (int v) => setState(() => _jumlahInput = v),
                      onSubmitted: (String _) => _simpan(),
                    ),
                    if (_jumlahInput > 0) ...<Widget>[
                      const SizedBox(height: SiataSpacing.s2),
                      Text(
                        terbilangRupiah(_jumlahInput),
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
                            label: 'Simpan',
                            icon: Icons.save_outlined,
                            loading: _saving,
                            onPressed: _saving ? null : _simpan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              Text(
                'Histori Pinjaman',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              if (history.isEmpty)
                const SiataStateView(
                  kind: SiataEmptyKind.empty,
                  title: 'Belum ada histori pinjaman.',
                )
              else
                SiataDenseTable<PinjamanRow>(
                  columns: <SiataTableColumn<PinjamanRow>>[
                    SiataTableColumn<PinjamanRow>(
                      label: 'NO',
                      text: (PinjamanRow r) => r.no,
                      flex: 2,
                      minWidth: 68,
                    ),
                    SiataTableColumn<PinjamanRow>(
                      label: 'TANGGAL',
                      text: (PinjamanRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      flex: 3,
                      minWidth: 92,
                    ),
                    SiataTableColumn<PinjamanRow>(
                      label: 'PINJAMAN',
                      text: (PinjamanRow r) => fmtRp(r.pinjaman),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PinjamanRow>(
                      label: 'SETORAN',
                      text: (PinjamanRow r) => fmtRp(r.setoran),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PinjamanRow>(
                      label: 'SISA',
                      text: (PinjamanRow r) => fmtRp(r.sisa),
                      numeric: true,
                      flex: 3,
                      minWidth: 88,
                    ),
                    SiataTableColumn<PinjamanRow>(
                      label: 'KETERANGAN',
                      text: (PinjamanRow r) => r.keterangan,
                      flex: 3,
                      minWidth: 96,
                    ),
                  ],
                  rows: history,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
