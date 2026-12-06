import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/nasabah_service.dart';
import 'tampilan_panel.dart';
import 'transaksi_service.dart';
import 'urut_generator.dart';

const List<String> _filterOptions = <String>[
  '- Pilih Pencarian -',
  'Nomor Rekening',
  'Nama',
  'Kode',
  'Setor',
  'Ambil',
  'Saldo',
];

const String _kodeLegenda =
    'KODE : 1 : Setoran 2 : Penarikan 3 : Koreksi 4 : Biaya Administrasi 5 : Saldo Tutup Buku';

class TransaksiScreen extends ConsumerStatefulWidget {
  const TransaksiScreen({super.key});

  @override
  ConsumerState<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends ConsumerState<TransaksiScreen> {
  final TextEditingController _nomorController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _cariController = TextEditingController();
  final FocusNode _nomorFocus = FocusNode();
  final FocusNode _jumlahFocus = FocusNode();

  DateTime _tanggal = _dateOnly(DateTime.now());
  KodeTrx _kode = KodeTrx.setoran;
  // CHKPRINT starts checked, as in the original form (Value = 1).
  bool _printKeBuku = true;
  bool _saveEnabled = true;
  bool _saving = false;
  bool _showingSaldoAkhir = false;
  int? _lastSavedSaldo;
  bool _koreksiHintShown = false;

  /// On tablet (`>=840`), left column switches between Form (`0`) & Riwayat (`1`).
  int _tabletLeftTab = 0;

  int? _activeNomor;
  String _lastNomorText = '';
  String _lastJumlahText = '';
  String _nextUrut = '';
  String _tglPattern = PrintSettings.defaultTgl;
  String _filterField = _filterOptions.first;
  String _searchQuery = '';

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    _nomorController.addListener(_onNomorChanged);
    _jumlahController.addListener(_onInputEdited);
    _jumlahFocus.addListener(_onJumlahFocusChanged);
    _cariController.addListener(_onSearchChanged);
    PrintSettings.load().then((PrintSettings s) {
      if (mounted) setState(() => _tglPattern = s.tgl);
    });
    // NOTE (Group G fix): Do NOT auto-request focus on _nomorFocus in initState()
    // or rebuild every second via a root clock timer; both cause Android IME to
    // lose mServedView when TransaksiScreen mounts offstage or during rebuilds.
    _refreshNextUrut();
  }

  @override
  void dispose() {
    _nomorController.removeListener(_onNomorChanged);
    _jumlahController.removeListener(_onInputEdited);
    _jumlahFocus.removeListener(_onJumlahFocusChanged);
    _cariController.removeListener(_onSearchChanged);
    _nomorController.dispose();
    _jumlahController.dispose();
    _cariController.dispose();
    _nomorFocus.dispose();
    _jumlahFocus.dispose();
    super.dispose();
  }

  void _onNomorChanged() {
    final text = _nomorController.text;
    if (text == _lastNomorText) return;
    _lastNomorText = text;
    final parsed = int.tryParse(text.trim());
    setState(() {
      _activeNomor = parsed;
      _showingSaldoAkhir = false;
      _saveEnabled = true;
    });
  }

  void _onInputEdited() {
    final text = _jumlahController.text;
    if (text == _lastJumlahText) return;
    _lastJumlahText = text;
    if (_showingSaldoAkhir || !_saveEnabled) {
      setState(() {
        _showingSaldoAkhir = false;
        _saveEnabled = true;
      });
    }
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _cariController.text);
  }

  Future<void> _onJumlahFocusChanged() async {
    if (!_jumlahFocus.hasFocus ||
        _kode != KodeTrx.koreksi ||
        _koreksiHintShown) {
      return;
    }
    _koreksiHintShown = true;
    await showInfo(
      context,
      'PENTING',
      'Untuk mengurangi saldo,\n gunakan tanda negatif (-). Contoh: -5000',
    );
  }

  Future<void> _refreshNextUrut() async {
    final db = ref.read(databaseProvider);
    final urut = await nextUrut(db.transaksiDao, _tanggal);
    if (mounted) {
      setState(() => _nextUrut = urut);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _tanggal = _dateOnly(picked));
    await _refreshNextUrut();
  }

  Future<void> _onNomorSubmitted(List<NasabahRow> allNasabah) async {
    final nomor = _activeNomor;
    if (nomor == null) {
      // TODO(spec): original shows this text from TXTNOMOR_Change (likely a
      // label, not a dialog); dialog title 'Nomor Salah' is an assumption.
      await showError(context, 'Nomor Salah', 'Silahkan ketik nomor nasabah');
      if (mounted) _nomorFocus.requestFocus();
      return;
    }
    final found = allNasabah.any((NasabahRow n) => n.nomor == nomor);
    if (!found) {
      await showError(context, 'Nomor Salah', 'Data tidak ditemukan!');
      if (mounted) _nomorFocus.requestFocus();
      return;
    }
    _jumlahFocus.requestFocus();
  }

  void _selectKode(KodeTrx kode) {
    setState(() {
      _kode = kode;
      _showingSaldoAkhir = false;
      _saveEnabled = true;
      if (kode != KodeTrx.koreksi && _jumlahController.text.contains('-')) {
        _jumlahController.text = _jumlahController.text.replaceAll('-', '');
      }
    });
  }

  Future<void> _simpan(NasabahRow? nasabah) async {
    if (_saving) return;
    final nomor = _activeNomor;
    if (nomor == null) {
      // TODO(spec): original shows this text from TXTNOMOR_Change (likely a
      // label, not a dialog); dialog title 'Nomor Salah' is an assumption.
      await showError(context, 'Nomor Salah', 'Silahkan ketik nomor nasabah');
      if (mounted) _nomorFocus.requestFocus();
      return;
    }

    final jumlah = parseRp(_jumlahController.text);
    if (_kode == KodeTrx.penarikan &&
        nasabah != null &&
        jumlah > 0 &&
        jumlah == nasabah.saldo) {
      final confirmed = await showConfirm(
        context,
        'Tarik Seluruhnya?',
        'Yakin ingin menarik tabungan seluruhnya?',
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _saving = true);
    try {
      final teller = ref.read(sessionProvider).teller ?? '';
      final result = await ref
          .read(transaksiServiceProvider)
          .simpan(
            nomor: nomor,
            tanggal: _tanggal,
            kode: _kode,
            jumlah: jumlah,
            teller: teller,
          );
      if (!mounted) return;
      switch (result) {
        case Err<int>(:final judul, :final pesan):
          setState(() => _saving = false);
          await showError(context, judul, pesan);
        case Ok<int>(:final value):
          setState(() {
            _lastSavedSaldo = value;
            _showingSaldoAkhir = true;
            _saveEnabled = false;
            _saving = false;
          });
          await _refreshNextUrut();
          if (!mounted) return;
          await showInfo(context, 'Sukses', 'Transaksi tersimpan!');
          if (!mounted) return;
          _nomorFocus.requestFocus();
          if (_printKeBuku) {
            await context.push('/cetak/buku?nomor=$nomor');
          } else {
            // TODO(spec): FRMTRANSAKSI includes a 'Cetak Struk' button;
            // procedures.txt has no post-save struk prompt, so offer it via a
            // non-blocking SnackBar when not printing directly to book.
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Cetak struk transaksi?'),
                action: SnackBarAction(
                  label: 'Cetak Struk',
                  onPressed: () {
                    if (mounted) {
                      context.push('/cetak/struk?nomor=$nomor');
                    }
                  },
                ),
              ),
            );
          }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _gantiTeller() async {
    final ok = await showConfirm(
      context,
      'Ganti teller',
      'Ganti teller?\nAplikasi akan ditutup',
    );
    if (ok && mounted) {
      ref.read(sessionProvider.notifier).clearTeller();
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(nasabahListProvider);
    ref.invalidate(transaksiAllProvider);
    if (_activeNomor != null) {
      ref.invalidate(transaksiByNomorProvider(_activeNomor!));
    }
    ref.invalidate(transaksiByTanggalProvider(toIsoDate(_tanggal)));
    final settings = await PrintSettings.load();
    if (mounted) setState(() => _tglPattern = settings.tgl);
    await _refreshNextUrut();
  }

  Future<void> _showDetailModal({
    required TransaksiRow trx,
    required String nama,
    String kelas = '',
  }) async {
    final kode = KodeTrx.fromCode(trx.trx);
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        final tokens = SiataTokens.of(ctx);
        return AlertDialog(
          title: Text(
            'Detail Transaksi',
            style: SiataTypography.lg.copyWith(color: tokens.text),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SiataStatusChip(
                    label: 'Nomor ${trx.urut}',
                    tone: SiataStatusTone.info,
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  Text(
                    nama.isEmpty ? 'Nasabah #${trx.nomor}' : nama,
                    style: SiataTypography.base.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (kelas.isNotEmpty)
                    Text(
                      '${trx.nomor} · $kelas',
                      style: SiataTypography.xs.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  const SizedBox(height: SiataSpacing.s3),
                  const Divider(),
                  const SizedBox(height: SiataSpacing.s2),
                  _detailRow(
                    tokens,
                    'Tanggal',
                    fmtTgl(fromIsoDate(trx.tanggal), _tglPattern),
                  ),
                  _detailRow(
                    tokens,
                    'TRX',
                    '${trx.trx} · ${kode?.label ?? trx.trx}',
                  ),
                  _detailRow(tokens, 'Setor', 'Rp ${fmtRp(trx.setor)}'),
                  _detailRow(tokens, 'Ambil', 'Rp ${fmtRp(trx.ambil)}'),
                  _detailRow(tokens, 'Saldo', 'Rp ${fmtRp(trx.saldo)}'),
                  _detailRow(tokens, 'Teller', trx.teller),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            SiataButton(
              label: 'Print Struk',
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/cetak/struk?nomor=${trx.nomor}');
              },
            ),
            SiataButton(
              label: 'Cetak Buku',
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/cetak/buku?nomor=${trx.nomor}');
              },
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
            width: 84,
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
    final colors = SiataColors.of(context);
    final animasi = ref.watch(settingRowProvider).value?.animasi ?? 3;
    final teller = ref.watch(sessionProvider).teller ?? '';
    final allNasabah = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    final allTransaksi =
        ref.watch(transaksiAllProvider).value ?? <TransaksiRow>[];

    NasabahRow? activeNasabah;
    if (_activeNomor != null) {
      for (final n in allNasabah) {
        if (n.nomor == _activeNomor) {
          activeNasabah = n;
          break;
        }
      }
    }

    final riwayatNasabah = _activeNomor == null
        ? <TransaksiRow>[]
        : (ref.watch(transaksiByNomorProvider(_activeNomor!)).value ??
              <TransaksiRow>[]);

    final dailyRowsRaw =
        ref.watch(transaksiByTanggalProvider(toIsoDate(_tanggal))).value ??
        <TransaksiRow>[];

    final namaByNomor = <int, String>{
      for (final n in allNasabah) n.nomor: n.nama,
    };
    final dailyRows = <DailyTrxRow>[
      for (final r in dailyRowsRaw)
        DailyTrxRow(trx: r, nama: namaByNomor[r.nomor] ?? ''),
    ];
    final filteredDaily = _applyDailyFilter(dailyRows);

    final grandTransaksi = allTransaksi.length;
    final totalTabungan = allNasabah.fold<int>(
      0,
      (int sum, NasabahRow r) => sum + r.saldo,
    );

    final isTablet = SiataBreakpoints.isExpanded(
      MediaQuery.sizeOf(context).width,
    );
    final nomor = _activeNomor;

    final toolbarActions = <Widget>[
      _toolbarAction(
        Icons.palette,
        'Setting Tampilan',
        () => showTampilanPanel(context),
      ),
      _toolbarAction(
        Icons.print_outlined,
        'Cetak Buku',
        () =>
            context.push('/cetak/buku${nomor != null ? '?nomor=$nomor' : ''}'),
      ),
      PopupMenuButton<String>(
        tooltip: 'Perangkat transaksi',
        icon: const Icon(Icons.more_vert_rounded, size: 20),
        onSelected: (String value) {
          switch (value) {
            case 'struk':
              context.push(
                '/cetak/struk${nomor != null ? '?nomor=$nomor' : ''}',
              );
            case 'bank':
              context.push('/bank');
            case 'nasabah':
              context.push('/nasabah');
            case 'setting-print':
              context.push('/setting-print');
            case 'refresh':
              _refresh();
          }
        },
        itemBuilder: (BuildContext _) => const <PopupMenuEntry<String>>[
          PopupMenuItem<String>(value: 'struk', child: Text('Cetak Struk')),
          PopupMenuItem<String>(value: 'bank', child: Text('Setor Bank')),
          PopupMenuItem<String>(value: 'nasabah', child: Text('Data Nasabah')),
          PopupMenuItem<String>(
            value: 'setting-print',
            child: Text('Setting Print'),
          ),
          PopupMenuItem<String>(value: 'refresh', child: Text('Refresh')),
        ],
      ),
    ];

    final formTab = _buildFormPanel(
      context: context,
      tokens: tokens,
      colors: colors,
      animasi: animasi,
      teller: teller,
      allNasabah: allNasabah,
      nasabah: activeNasabah,
      grandTransaksi: grandTransaksi,
      totalTabungan: totalTabungan,
    );

    final riwayatTab = _buildRiwayatPanel(
      tokens: tokens,
      nasabah: activeNasabah,
      riwayat: riwayatNasabah,
    );

    final harianTab = _buildDailyPanel(
      tokens: tokens,
      rows: filteredDaily,
      grandTransaksi: grandTransaksi,
      totalTabungan: totalTabungan,
      teller: teller,
    );

    if (isTablet) {
      return AppScaffold(
        title: 'Transaksi Tabungan',
        subtitle: 'Operasional / Tablet',
        actions: toolbarActions,
        body: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                flex: 5,
                child: Column(
                  children: <Widget>[
                    Container(
                      color: tokens.card,
                      padding: const EdgeInsets.symmetric(
                        horizontal: SiataSpacing.s3,
                        vertical: SiataSpacing.s2,
                      ),
                      child: Row(
                        children: <Widget>[
                          _SegmentedChipButton(
                            label: 'Transaksi',
                            selected: _tabletLeftTab == 0,
                            onTap: () => setState(() => _tabletLeftTab = 0),
                          ),
                          const SizedBox(width: SiataSpacing.s2),
                          _SegmentedChipButton(
                            label: 'Riwayat',
                            selected: _tabletLeftTab == 1,
                            onTap: () => setState(() => _tabletLeftTab = 1),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, thickness: 1, color: tokens.border),
                    Expanded(child: _tabletLeftTab == 0 ? formTab : riwayatTab),
                  ],
                ),
              ),
              VerticalDivider(width: 1, thickness: 1, color: tokens.border),
              Expanded(flex: 6, child: harianTab),
            ],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: tokens.bg,
        appBar: AppBar(
          backgroundColor: tokens.card,
          foregroundColor: tokens.text,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Transaksi Tabungan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SiataTypography.xl.copyWith(color: tokens.text),
              ),
              Text(
                'Operasional / Tabungan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SiataTypography.xs.copyWith(color: tokens.textMuted),
              ),
            ],
          ),
          actions: toolbarActions,
          bottom: TabBar(
            labelColor: tokens.primary,
            unselectedLabelColor: tokens.textMuted,
            indicatorColor: tokens.primary,
            dividerColor: tokens.border,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            tabs: const <Widget>[
              Tab(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Transaksi'),
                ),
              ),
              Tab(
                child: FittedBox(fit: BoxFit.scaleDown, child: Text('Riwayat')),
              ),
              Tab(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Transaksi Harian'),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(children: <Widget>[formTab, riwayatTab, harianTab]),
        ),
      ),
    );
  }

  Widget _toolbarAction(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 34, height: 36),
      onPressed: onPressed,
    );
  }

  Widget _buildFormPanel({
    required BuildContext context,
    required SiataTokens tokens,
    required SiataColors colors,
    required int animasi,
    required String teller,
    required List<NasabahRow> allNasabah,
    required NasabahRow? nasabah,
    required int grandTransaksi,
    required int totalTabungan,
  }) {
    final displaySaldo = _showingSaldoAkhir
        ? (_lastSavedSaldo ?? 0)
        : (nasabah?.saldo ?? 0);
    final displayTitle = _showingSaldoAkhir ? 'SALDO AKHIR' : 'SALDO AWAL';

    final nomorInputEmpty =
        _activeNomor == null && _nomorController.text.trim().isEmpty;
    final nomorNotFound = !nomorInputEmpty && nasabah == null;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        SiataSpacing.s4,
        SiataSpacing.s3,
        SiataSpacing.s4,
        SiataSpacing.s8,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SiataBreakpoints.formMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Meta strip: Tanggal + No. transaksi + Teller
              SiataSectionCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: SiataSpacing.s3,
                  vertical: SiataSpacing.s2,
                ),
                child: Wrap(
                  spacing: SiataSpacing.s2,
                  runSpacing: SiataSpacing.s2,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    InkWell(
                      onTap: _pickDate,
                      onDoubleTap: _pickDate,
                      borderRadius: BorderRadius.circular(SiataRadius.control),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.calendar_month_outlined,
                              size: 16,
                              color: tokens.primary,
                            ),
                            const SizedBox(width: SiataSpacing.s1),
                            Flexible(
                              child: Text(
                                fmtTglPanjang(_tanggal),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: SiataSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SiataSpacing.s2,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.cardSubtle,
                            borderRadius: BorderRadius.circular(
                              SiataRadius.control,
                            ),
                          ),
                          child: Text(
                            _nextUrut,
                            style: SiataTypography.xs.copyWith(
                              color: tokens.textMuted,
                              fontWeight: FontWeight.w600,
                              fontFeatures: SiataTypography.tabularFeatures,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _gantiTeller,
                          borderRadius: BorderRadius.circular(
                            SiataRadius.control,
                          ),
                          child: Tooltip(
                            message: 'Klik untuk mengganti nama kasir',
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SiataSpacing.s2,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.primarySoft,
                                borderRadius: BorderRadius.circular(
                                  SiataRadius.control,
                                ),
                              ),
                              child: Text(
                                teller.isEmpty ? 'Teller' : teller,
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s3),
              // Customer display + KPI balance card
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            displayTitle,
                            style: SiataTypography.xs.copyWith(
                              color: tokens.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        SiataStatusChip(
                          label: _kode.label,
                          tone: _kode == KodeTrx.penarikan
                              ? SiataStatusTone.warning
                              : _kode == KodeTrx.koreksi
                              ? SiataStatusTone.info
                              : SiataStatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        fmtRp(displaySaldo),
                        style: SiataTypography.kpi.copyWith(color: tokens.text),
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(SiataRadius.control),
                      child: _AnimatedNasabahBanner(
                        text: nomorNotFound
                            ? 'Data tidak ditemukan!'
                            : nasabah == null
                            ? 'Silahkan Ketik Nomor Nasabah'
                            : '${nasabah.nama}${nasabah.kelas.isEmpty ? '' : ' (${nasabah.kelas})'}',
                        animasi: animasi,
                        colors: colors,
                      ),
                    ),
                    if (nasabah != null &&
                        nasabah.alamat.isNotEmpty) ...<Widget>[
                      const SizedBox(height: SiataSpacing.s1),
                      Text(
                        nasabah.alamat,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s3),
              // Kode Segmented Control
              Row(
                children: <Widget>[
                  for (final k in <KodeTrx>[
                    KodeTrx.setoran,
                    KodeTrx.penarikan,
                    KodeTrx.koreksi,
                  ]) ...<Widget>[
                    Expanded(
                      child: _KodeSegment(
                        label: k.label,
                        selected: _kode == k,
                        onTap: () => _selectKode(k),
                      ),
                    ),
                    if (k != KodeTrx.koreksi)
                      const SizedBox(width: SiataSpacing.s2),
                  ],
                ],
              ),
              const SizedBox(height: SiataSpacing.s3),
              // Input card: NOMOR + MoneyField + Print ke Buku + Simpan
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: NumberField(
                            key: const ValueKey<String>('transaksi-nomor'),
                            controller: _nomorController,
                            focusNode: _nomorFocus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (String _) =>
                                _onNomorSubmitted(allNasabah),
                            decoration: const InputDecoration(
                              labelText: 'NOMOR',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        Expanded(
                          flex: 3,
                          child: MoneyField(
                            key: const ValueKey<String>('transaksi-jumlah'),
                            controller: _jumlahController,
                            focusNode: _jumlahFocus,
                            allowNegative: _kode == KodeTrx.koreksi,
                            labelText: _kode == KodeTrx.penarikan
                                ? 'AMBIL Rp'
                                : 'SETOR Rp',
                            textInputAction: TextInputAction.done,
                            onSubmitted: (String _) => _simpan(nasabah),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Tooltip(
                            message: 'Cetak transaksi ke buku',
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _printKeBuku = !_printKeBuku),
                              borderRadius: BorderRadius.circular(
                                SiataRadius.control,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Checkbox(
                                      value: _printKeBuku,
                                      onChanged: (bool? v) => setState(
                                        () => _printKeBuku = v ?? false,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        'Print ke Buku',
                                        style: SiataTypography.sm.copyWith(
                                          color: colors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        SiataButton(
                          label: 'Simpan',
                          icon: Icons.save_outlined,
                          loading: _saving,
                          onPressed: _saveEnabled && !_saving
                              ? () => _simpan(nasabah)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s3),
              // Summary footer + legend
              SiataSectionCard(
                color: tokens.cardSubtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: SiataSpacing.s3,
                  vertical: SiataSpacing.s2 + 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: SiataSpacing.s4,
                      runSpacing: SiataSpacing.s1,
                      alignment: WrapAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Grand Transaksi: ${fmtRp(grandTransaksi)}',
                          style: SiataTypography.xs.copyWith(
                            color: tokens.text,
                            fontWeight: FontWeight.w600,
                            fontFeatures: SiataTypography.tabularFeatures,
                          ),
                        ),
                        Text(
                          'Total Tabungan: Rp ${fmtRp(totalTabungan)}',
                          style: SiataTypography.xs.copyWith(
                            color: tokens.primary,
                            fontWeight: FontWeight.w700,
                            fontFeatures: SiataTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s1),
                    Text(
                      _kodeLegenda,
                      style: SiataTypography.xs.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiwayatPanel({
    required SiataTokens tokens,
    required NasabahRow? nasabah,
    required List<TransaksiRow> riwayat,
  }) {
    if (nasabah == null) {
      return const Padding(
        padding: EdgeInsets.all(SiataSpacing.s4),
        child: Center(
          child: SiataStateView(
            kind: SiataEmptyKind.empty,
            title: 'Silahkan Ketik Nomor Nasabah',
            message: 'Masukkan nomor rekening pada tab Transaksi untuk melihat riwayat nasabah.',
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final headerCard = Padding(
          padding: const EdgeInsets.fromLTRB(
            SiataSpacing.s4,
            SiataSpacing.s3,
            SiataSpacing.s4,
            SiataSpacing.s2,
          ),
          child: SiataBalanceCard(
            label:
                '${nasabah.nama}${nasabah.kelas.isEmpty ? '' : ' · ${nasabah.kelas}'}',
            value: 'Rp ${fmtRp(nasabah.saldo)}',
            subtitle: 'Rekening ${nasabah.nomor} · ${riwayat.length} transaksi',
          ),
        );
        final tableArea = riwayat.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(SiataSpacing.s4),
                child: SiataStateView(
                  kind: SiataEmptyKind.empty,
                  title: 'Belum ada transaksi',
                  message: 'Nasabah ini belum memiliki riwayat transaksi.',
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SiataSpacing.s4,
                  0,
                  SiataSpacing.s4,
                  SiataSpacing.s4,
                ),
                child: SiataDenseTable<TransaksiRow>(
                  columns: <SiataTableColumn<TransaksiRow>>[
                    SiataTableColumn<TransaksiRow>(
                      label: 'TANGGAL',
                      text: (TransaksiRow r) =>
                          fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
                      minWidth: 94,
                      flex: 3,
                    ),
                    SiataTableColumn<TransaksiRow>(
                      label: 'TRX',
                      text: (TransaksiRow r) => r.trx,
                      minWidth: 44,
                      flex: 1,
                    ),
                    SiataTableColumn<TransaksiRow>(
                      label: 'SETOR',
                      text: (TransaksiRow r) => fmtRp(r.setor),
                      numeric: true,
                      minWidth: 80,
                      flex: 2,
                    ),
                    SiataTableColumn<TransaksiRow>(
                      label: 'AMBIL',
                      text: (TransaksiRow r) => fmtRp(r.ambil),
                      numeric: true,
                      minWidth: 80,
                      flex: 2,
                    ),
                    SiataTableColumn<TransaksiRow>(
                      label: 'SALDO',
                      text: (TransaksiRow r) => fmtRp(r.saldo),
                      numeric: true,
                      minWidth: 88,
                      flex: 3,
                    ),
                  ],
                  rows: riwayat,
                  onRowTap: (TransaksiRow r, int _) => _showDetailModal(
                    trx: r,
                    nama: nasabah.nama,
                    kelas: nasabah.kelas,
                  ),
                ),
              );
        if (box.maxHeight < 420) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[headerCard, tableArea],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            headerCard,
            Expanded(child: tableArea),
          ],
        );
      },
    );
  }

  Widget _buildDailyPanel({
    required SiataTokens tokens,
    required List<DailyTrxRow> rows,
    required int grandTransaksi,
    required int totalTabungan,
    required String teller,
  }) {
    final sumSetor = rows.fold<int>(
      0,
      (int a, DailyTrxRow r) => a + r.trx.setor,
    );
    final sumAmbil = rows.fold<int>(
      0,
      (int a, DailyTrxRow r) => a + r.trx.ambil,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final headerCard = Padding(
          padding: const EdgeInsets.fromLTRB(
            SiataSpacing.s3,
            SiataSpacing.s3,
            SiataSpacing.s3,
            SiataSpacing.s2,
          ),
          child: SiataSectionCard(
            padding: const EdgeInsets.symmetric(
              horizontal: SiataSpacing.s3,
              vertical: SiataSpacing.s2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        child: Text(
                          'LAPORAN TRANSAKSI TANGGAL : ${fmtTglPanjang(_tanggal)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SiataTypography.xs.copyWith(
                            color: tokens.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: SiataSpacing.s2),
                    _LiveClockText(color: tokens.primary),
                  ],
                ),
                const SizedBox(height: SiataSpacing.s2),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _filterField,
                        isExpanded: true,
                        style: SiataTypography.xs.copyWith(color: tokens.text),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                        ),
                        items: <DropdownMenuItem<String>>[
                          for (final opt in _filterOptions)
                            DropdownMenuItem<String>(
                              value: opt,
                              child: Text(opt),
                            ),
                        ],
                        onChanged: (String? v) {
                          if (v == null) return;
                          setState(() {
                            _filterField = v;
                            if (v == _filterOptions.first) {
                              _cariController.clear();
                              _searchQuery = '';
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: SiataSpacing.s2),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _cariController,
                        enabled: _filterField != _filterOptions.first,
                        style: SiataTypography.xs.copyWith(color: tokens.text),
                        decoration: const InputDecoration(
                          hintText: 'Pencarian',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        final tableArea = rows.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(SiataSpacing.s3),
                child: SiataStateView(
                  kind: _searchQuery.trim().isNotEmpty
                      ? SiataEmptyKind.emptySearch
                      : SiataEmptyKind.empty,
                  title: _searchQuery.trim().isNotEmpty
                      ? 'Tidak ada hasil untuk pencarian ini.'
                      : 'Belum ada transaksi hari ini.',
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: SiataSpacing.s3,
                ),
                child: SiataDenseTable<DailyTrxRow>(
                  columns: <SiataTableColumn<DailyTrxRow>>[
                    SiataTableColumn<DailyTrxRow>(
                      label: 'TANGGAL',
                      text: (DailyTrxRow r) =>
                          fmtTgl(fromIsoDate(r.trx.tanggal), _tglPattern),
                      minWidth: 88,
                      flex: 2,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'NOMOR',
                      text: (DailyTrxRow r) => r.trx.nomor.toString(),
                      minWidth: 64,
                      flex: 1,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'NAMA',
                      text: (DailyTrxRow r) => r.nama,
                      minWidth: 104,
                      flex: 3,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'TRX',
                      text: (DailyTrxRow r) => r.trx.trx,
                      minWidth: 44,
                      flex: 1,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'SETOR',
                      text: (DailyTrxRow r) => fmtRp(r.trx.setor),
                      numeric: true,
                      minWidth: 80,
                      flex: 2,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'AMBIL',
                      text: (DailyTrxRow r) => fmtRp(r.trx.ambil),
                      numeric: true,
                      minWidth: 80,
                      flex: 2,
                    ),
                    SiataTableColumn<DailyTrxRow>(
                      label: 'SALDO',
                      text: (DailyTrxRow r) => fmtRp(r.trx.saldo),
                      numeric: true,
                      minWidth: 84,
                      flex: 2,
                    ),
                  ],
                  rows: rows,
                  onRowTap: (DailyTrxRow r, int _) =>
                      _showDetailModal(trx: r.trx, nama: r.nama),
                ),
              );
        final footer = Container(
          color: tokens.card,
          padding: const EdgeInsets.symmetric(
            horizontal: SiataSpacing.s3,
            vertical: SiataSpacing.s2,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _dailyFooterCol(
                  tokens,
                  'Jumlah Transaksi',
                  fmtRp(rows.length),
                ),
              ),
              const SizedBox(width: SiataSpacing.s2),
              Expanded(
                child: _dailyFooterCol(tokens, 'Jumlah Setor', fmtRp(sumSetor)),
              ),
              const SizedBox(width: SiataSpacing.s2),
              Expanded(
                child: _dailyFooterCol(tokens, 'Jumlah Ambil', fmtRp(sumAmbil)),
              ),
            ],
          ),
        );
        if (box.maxHeight < 420) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[headerCard, tableArea, footer],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            headerCard,
            Expanded(child: tableArea),
            footer,
          ],
        );
      },
    );
  }

  List<DailyTrxRow> _applyDailyFilter(List<DailyTrxRow> rows) {
    final q = _searchQuery.trim().toLowerCase();
    if (_filterField == _filterOptions.first || q.isEmpty) {
      return rows;
    }
    return rows.where((DailyTrxRow row) {
      switch (_filterField) {
        case 'Nomor Rekening':
          return row.trx.nomor.toString().contains(q);
        case 'Nama':
          return row.nama.toLowerCase().contains(q);
        case 'Kode':
          final label = (KodeTrx.fromCode(row.trx.trx)?.label ?? '')
              .toLowerCase();
          return row.trx.trx.toLowerCase().contains(q) || label.contains(q);
        case 'Setor':
          return _matchesAmount(row.trx.setor, q);
        case 'Ambil':
          return _matchesAmount(row.trx.ambil, q);
        case 'Saldo':
          return _matchesAmount(row.trx.saldo, q);
        default:
          return true;
      }
    }).toList();
  }

  bool _matchesAmount(int amount, String query) {
    final normalized = query.replaceAll('.', '').replaceAll(',', '');
    return amount.toString().contains(normalized) ||
        fmtRp(amount).toLowerCase().contains(query);
  }

  Widget _dailyFooterCol(SiataTokens tokens, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SiataSpacing.s2,
        vertical: SiataSpacing.s1 + 2,
      ),
      decoration: BoxDecoration(
        color: tokens.cardSubtle,
        borderRadius: BorderRadius.circular(SiataRadius.control),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: SiataTypography.xs.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w700,
                fontFeatures: SiataTypography.tabularFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Isolated 1-second clock ticker so its `setState` does NOT rebuild the outer
/// `TransaksiScreen` or disrupt active TextInput/IME connections.
class _LiveClockText extends StatefulWidget {
  const _LiveClockText({required this.color});

  final Color color;

  @override
  State<_LiveClockText> createState() => _LiveClockTextState();
}

class _LiveClockTextState extends State<_LiveClockText> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';
    return Text(
      'J A M $timeStr',
      style: SiataTypography.xs.copyWith(
        color: widget.color,
        fontWeight: FontWeight.w700,
        fontFeatures: SiataTypography.tabularFeatures,
      ),
    );
  }
}

class _SegmentedChipButton extends StatelessWidget {
  const _SegmentedChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SiataRadius.control),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SiataSpacing.s3,
          vertical: SiataSpacing.s1 + 2,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.primarySoft : tokens.cardSubtle,
          borderRadius: BorderRadius.circular(SiataRadius.control),
          border: Border.all(color: selected ? tokens.primary : tokens.border),
        ),
        child: Text(
          label,
          style: SiataTypography.xs.copyWith(
            color: selected ? tokens.primary : tokens.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _KodeSegment extends StatelessWidget {
  const _KodeSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SiataRadius.control),
      child: AnimatedContainer(
        duration: SiataMotion.duration(context),
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? tokens.primary : tokens.card,
          borderRadius: BorderRadius.circular(SiataRadius.control),
          border: Border.all(
            color: selected ? tokens.primary : tokens.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: SiataTypography.xs.copyWith(
              color: selected ? tokens.onPrimary : tokens.text,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedNasabahBanner extends StatefulWidget {
  const _AnimatedNasabahBanner({
    required this.text,
    required this.animasi,
    required this.colors,
  });

  final String text;
  final int animasi;
  final SiataColors colors;

  @override
  State<_AnimatedNasabahBanner> createState() => _AnimatedNasabahBannerState();
}

class _AnimatedNasabahBannerState extends State<_AnimatedNasabahBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _marquee = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void initState() {
    super.initState();
    _syncMarquee();
  }

  @override
  void didUpdateWidget(covariant _AnimatedNasabahBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animasi != widget.animasi) {
      _syncMarquee();
    }
  }

  void _syncMarquee() {
    if (widget.animasi == 3) {
      if (!_marquee.isAnimating) _marquee.repeat();
    } else {
      _marquee.stop();
    }
  }

  @override
  void dispose() {
    _marquee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: widget.colors.onPrimary,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );

    Widget content;
    switch (widget.animasi) {
      case 1:
        content = TweenAnimationBuilder<double>(
          key: ValueKey<String>('fade:${widget.text}'),
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 450),
          builder: (BuildContext _, double v, Widget? child) =>
              Opacity(opacity: v, child: child),
          child: Center(
            child: Text(
              widget.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        );
      case 2:
        content = TweenAnimationBuilder<Offset>(
          key: ValueKey<String>('slide:${widget.text}'),
          tween: Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero),
          duration: const Duration(milliseconds: 350),
          builder: (BuildContext _, Offset offset, Widget? child) =>
              FractionalTranslation(translation: offset, child: child),
          child: Center(
            child: Text(
              widget.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        );
      case 3:
        // Measure with the style and scaler the Text actually renders with,
        // otherwise the box is too narrow and the tail gets clipped.
        final painter = TextPainter(
          text: TextSpan(
            text: widget.text,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final textW = painter.width;
        content = LayoutBuilder(
          builder: (BuildContext _, BoxConstraints box) {
            return AnimatedBuilder(
              animation: _marquee,
              builder: (BuildContext _, Widget? child) {
                final dx =
                    box.maxWidth - _marquee.value * (box.maxWidth + textW);
                return Stack(
                  children: <Widget>[
                    Positioned(
                      left: dx,
                      top: 0,
                      bottom: 0,
                      width: textW + 8,
                      child: Center(
                        child: Text(widget.text, style: style, softWrap: false),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      default:
        content = Center(
          child: Text(
            widget.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        );
    }

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(gradient: widget.colors.gradient()),
      child: ClipRect(child: content),
    );
  }
}
