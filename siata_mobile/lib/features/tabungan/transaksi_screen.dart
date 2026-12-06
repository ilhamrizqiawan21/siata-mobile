import 'dart:async';
import 'dart:math' as math;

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
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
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

  int? _activeNomor;
  String _lastNomorText = '';
  String _lastJumlahText = '';
  String _nextUrut = '';
  String _tglPattern = PrintSettings.defaultTgl;
  String _filterField = _filterOptions.first;
  String _searchQuery = '';
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    _nomorController.addListener(_onNomorChanged);
    _jumlahController.addListener(_onInputEdited);
    _jumlahFocus.addListener(_onJumlahFocusChanged);
    _cariController.addListener(_onSearchChanged);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    PrintSettings.load().then((PrintSettings s) {
      if (mounted) setState(() => _tglPattern = s.tgl);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nomorFocus.requestFocus();
    });
    _refreshNextUrut();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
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
          await showError(context, judul, pesan);
        case Ok<int>(:final value):
          setState(() {
            _lastSavedSaldo = value;
            _showingSaldoAkhir = true;
            _saveEnabled = false;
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

  @override
  Widget build(BuildContext context) {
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

    final isTablet = MediaQuery.sizeOf(context).width >= 600;

    final leftPanel = _buildLeftPanel(
      context: context,
      colors: colors,
      animasi: animasi,
      teller: teller,
      allNasabah: allNasabah,
      nasabah: activeNasabah,
      riwayat: riwayatNasabah,
      grandTransaksi: grandTransaksi,
      totalTabungan: totalTabungan,
      isTablet: isTablet,
    );

    final rightPanel = _buildRightPanel(colors: colors, rows: filteredDaily);

    if (isTablet) {
      return Scaffold(
        appBar: _buildAppBar(colors),
        body: SafeArea(
          top: false,
          child: Row(
            children: <Widget>[
              Expanded(flex: 7365, child: leftPanel),
              const VerticalDivider(width: 1),
              Expanded(flex: 7575, child: rightPanel),
            ],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _buildAppBar(
          colors,
          bottom: TabBar(
            labelColor: colors.foreColor,
            unselectedLabelColor: colors.foreColor.withValues(alpha: 0.7),
            indicatorColor: colors.foreColor,
            tabs: const <Widget>[
              Tab(text: 'Transaksi'),
              Tab(text: 'Transaksi Harian'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(children: <Widget>[leftPanel, rightPanel]),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    SiataColors colors, {
    PreferredSizeWidget? bottom,
  }) {
    final nomor = _activeNomor;
    return AppBar(
      foregroundColor: colors.foreColor,
      flexibleSpace: const GradientHeader(height: double.infinity),
      titleSpacing: 0,
      title: const Text(
        'Tabungan',
        style: TextStyle(fontSize: 18),
        overflow: TextOverflow.ellipsis,
      ),
      bottom: bottom,
      actions: <Widget>[
        _toolbarAction(
          Icons.print,
          'Cetak Buku',
          () => context.push(
            '/cetak/buku${nomor != null ? '?nomor=$nomor' : ''}',
          ),
        ),
        _toolbarAction(
          Icons.receipt_long,
          'Cetak Struk',
          () => context.push(
            '/cetak/struk${nomor != null ? '?nomor=$nomor' : ''}',
          ),
        ),
        _toolbarAction(
          Icons.account_balance,
          'Setor Bank',
          () => context.push('/bank'),
        ),
        _toolbarAction(
          Icons.people,
          'Data Nasabah',
          () => context.push('/nasabah'),
        ),
        _toolbarAction(
          Icons.palette,
          'Setting Tampilan',
          () => showTampilanPanel(context),
        ),
        _toolbarAction(
          Icons.settings,
          'Setting Print',
          () => context.push('/setting-print'),
        ),
        _toolbarAction(Icons.refresh, 'Refresh', _refresh),
      ],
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

  Widget _buildLeftPanel({
    required BuildContext context,
    required SiataColors colors,
    required int animasi,
    required String teller,
    required List<NasabahRow> allNasabah,
    required NasabahRow? nasabah,
    required List<TransaksiRow> riwayat,
    required int grandTransaksi,
    required int totalTabungan,
    required bool isTablet,
  }) {
    final displaySaldo = _showingSaldoAkhir
        ? (_lastSavedSaldo ?? 0)
        : (nasabah?.saldo ?? 0);
    final displayTitle = _showingSaldoAkhir ? 'SALDO AKHIR' : 'SALDO AWAL';

    final topSection = Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 1. Date + URUT + Teller strip
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onDoubleTap: _pickDate,
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.calendar_month, size: 20),
                        tooltip: 'Klik 2x untuk ubah tanggal',
                        visualDensity: VisualDensity.compact,
                        onPressed: _pickDate,
                      ),
                      Expanded(
                        child: Text(
                          fmtTglPanjang(_tanggal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.foreColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: _gantiTeller,
                child: Tooltip(
                  message: 'Klik untuk mengganti nama kasir',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    color: const Color(0xFF404040),
                    child: Text(
                      teller.isEmpty ? 'Teller' : teller,
                      style: const TextStyle(
                        color: Color(0xFF00FF00),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 2. Display Card + Animated Customer Name
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GradientHeader(
                  height: 32,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        _kode.label,
                        style: TextStyle(
                          color: colors.foreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _nextUrut,
                        style: const TextStyle(
                          color: Color(0xFF00FF00),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: const Color(0xFF404040),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        displayTitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            fmtRp(displaySaldo),
                            style: const TextStyle(
                              color: Color(0xFF30DAF8),
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _AnimatedNasabahBanner(
                  text: nasabah == null
                      ? 'Silahkan Ketik Nomor Nasabah'
                      : '${nasabah.nama}${nasabah.kelas.isEmpty ? '' : ' (${nasabah.kelas})'}',
                  animasi: animasi,
                  colors: colors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 3. Kode Segmented Control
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
                if (k != KodeTrx.koreksi) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // 4. Nomor & MoneyField
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 2,
                child: NumberField(
                  controller: _nomorController,
                  focusNode: _nomorFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (String _) => _onNomorSubmitted(allNasabah),
                  decoration: const InputDecoration(
                    labelText: 'NOMOR',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: MoneyField(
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
          const SizedBox(height: 6),
          // 5. Print ke Buku & Simpan
          Row(
            children: <Widget>[
              Expanded(
                child: Tooltip(
                  message: 'Cetak transaksi ke buku',
                  child: InkWell(
                    onTap: () => setState(() => _printKeBuku = !_printKeBuku),
                    child: Row(
                      children: <Widget>[
                        Checkbox(
                          value: _printKeBuku,
                          onChanged: (bool? v) =>
                              setState(() => _printKeBuku = v ?? false),
                        ),
                        Expanded(
                          child: Text(
                            'Print ke Buku',
                            style: TextStyle(
                              color: colors.foreColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 130,
                child: LvButton(
                  caption: 'Simpan',
                  icon: Icons.save,
                  tooltip: 'Simpan',
                  height: 40,
                  onPressed: _saveEnabled && !_saving
                      ? () => _simpan(nasabah)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // 6. Legenda
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(gradient: colors.gradient()),
            child: Text(
              _kodeLegenda,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.foreColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    final table = DataTableView<TransaksiRow>(
      columns: <TableColumn<TransaksiRow>>[
        TableColumn<TransaksiRow>(
          label: 'TANGGAL',
          text: (TransaksiRow r) => fmtTgl(fromIsoDate(r.tanggal), _tglPattern),
          compare: (TransaksiRow r) => r.tanggal,
          flex: 3,
          minWidth: 94,
        ),
        TableColumn<TransaksiRow>(
          label: 'TRX',
          text: (TransaksiRow r) => r.trx,
          flex: 2,
          minWidth: 48,
        ),
        TableColumn<TransaksiRow>(
          label: 'SETOR',
          text: (TransaksiRow r) => fmtRp(r.setor),
          compare: (TransaksiRow r) => r.setor,
          alignRight: true,
          flex: 3,
          minWidth: 84,
        ),
        TableColumn<TransaksiRow>(
          label: 'AMBIL',
          text: (TransaksiRow r) => fmtRp(r.ambil),
          compare: (TransaksiRow r) => r.ambil,
          alignRight: true,
          flex: 3,
          minWidth: 84,
        ),
        TableColumn<TransaksiRow>(
          label: 'SALDO',
          text: (TransaksiRow r) => fmtRp(r.saldo),
          compare: (TransaksiRow r) => r.saldo,
          alignRight: true,
          flex: 3,
          minWidth: 88,
        ),
      ],
      rows: riwayat,
    );

    final footer = Container(
      color: const Color(0xFFE0E0E0),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'Grand Transaksi',
                style: TextStyle(color: Colors.black, fontSize: 12),
              ),
              const SizedBox(width: 6),
              _yellowBox(fmtRp(grandTransaksi)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'Total Tabungan',
                style: TextStyle(color: Colors.black, fontSize: 12),
              ),
              const SizedBox(width: 6),
              _yellowBox(fmtRp(totalTabungan)),
            ],
          ),
        ],
      ),
    );

    if (isTablet) {
      return Column(
        children: <Widget>[
          topSection,
          Expanded(child: table),
          footer,
        ],
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        if (box.maxHeight >= 520) {
          return Column(
            children: <Widget>[
              topSection,
              Expanded(child: table),
              footer,
            ],
          );
        }
        final tableHeight = math.max(180.0, box.maxHeight - 360);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              topSection,
              SizedBox(height: tableHeight, child: table),
              footer,
            ],
          ),
        );
      },
    );
  }

  Widget _buildRightPanel({
    required SiataColors colors,
    required List<DailyTrxRow> rows,
  }) {
    final sumSetor = rows.fold<int>(
      0,
      (int a, DailyTrxRow r) => a + r.trx.setor,
    );
    final sumAmbil = rows.fold<int>(
      0,
      (int a, DailyTrxRow r) => a + r.trx.ambil,
    );
    final timeStr =
        '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GradientHeader(
          height: 46,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'LAPORAN TRANSAKSI TANGGAL : ${fmtTglPanjang(_tanggal)}',
                  style: TextStyle(
                    color: colors.foreColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'J A M $timeStr',
                  style: TextStyle(
                    color: colors.foreColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: _filterField,
                  isExpanded: true,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Colors.black, fontSize: 13),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                  items: <DropdownMenuItem<String>>[
                    for (final opt in _filterOptions)
                      DropdownMenuItem<String>(value: opt, child: Text(opt)),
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
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _cariController,
                  enabled: _filterField != _filterOptions.first,
                  style: const TextStyle(color: Colors.black, fontSize: 13),
                  cursorColor: Colors.black,
                  decoration: const InputDecoration(
                    hintText: 'Pencarian',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: DataTableView<DailyTrxRow>(
            columns: <TableColumn<DailyTrxRow>>[
              TableColumn<DailyTrxRow>(
                label: 'TANGGAL',
                text: (DailyTrxRow r) =>
                    fmtTgl(fromIsoDate(r.trx.tanggal), _tglPattern),
                compare: (DailyTrxRow r) => r.trx.tanggal,
                flex: 3,
                minWidth: 96,
              ),
              TableColumn<DailyTrxRow>(
                label: 'NOMOR',
                text: (DailyTrxRow r) => r.trx.nomor.toString(),
                compare: (DailyTrxRow r) => r.trx.nomor,
                flex: 2,
                minWidth: 76,
              ),
              TableColumn<DailyTrxRow>(
                label: 'NAMA',
                text: (DailyTrxRow r) => r.nama,
                flex: 4,
                minWidth: 110,
              ),
              TableColumn<DailyTrxRow>(
                label: 'TRX',
                text: (DailyTrxRow r) => r.trx.trx,
                flex: 2,
                minWidth: 52,
              ),
              TableColumn<DailyTrxRow>(
                label: 'SETOR',
                text: (DailyTrxRow r) => fmtRp(r.trx.setor),
                compare: (DailyTrxRow r) => r.trx.setor,
                alignRight: true,
                flex: 3,
                minWidth: 88,
              ),
              TableColumn<DailyTrxRow>(
                label: 'AMBIL',
                text: (DailyTrxRow r) => fmtRp(r.trx.ambil),
                compare: (DailyTrxRow r) => r.trx.ambil,
                alignRight: true,
                flex: 3,
                minWidth: 88,
              ),
              TableColumn<DailyTrxRow>(
                label: 'SALDO',
                text: (DailyTrxRow r) => fmtRp(r.trx.saldo),
                compare: (DailyTrxRow r) => r.trx.saldo,
                alignRight: true,
                flex: 3,
                minWidth: 92,
              ),
            ],
            rows: rows,
          ),
        ),
        Container(
          color: const Color(0xFFE0E0E0),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _dailyFooterCol('Jumlah Transaksi', fmtRp(rows.length)),
              ),
              const SizedBox(width: 6),
              Expanded(child: _dailyFooterCol('Jumlah Setor', fmtRp(sumSetor))),
              const SizedBox(width: 6),
              Expanded(child: _dailyFooterCol('Jumlah Ambil', fmtRp(sumAmbil))),
            ],
          ),
        ),
      ],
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

  String _two(int n) => n.toString().padLeft(2, '0');

  Widget _dailyFooterCol(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(color: Colors.black, fontSize: 11),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: double.infinity,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            color: const Color(0xFFFFFF80),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _yellowBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      color: const Color(0xFFFFFF80),
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 12,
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
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? primary : const Color(0xFF404040),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? Colors.white : Colors.white24,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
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
      color: widget.colors.foreColor,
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
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: TextDirection.ltr,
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
                      width: textW + 2,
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
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(gradient: widget.colors.gradient()),
      child: ClipRect(child: content),
    );
  }
}
