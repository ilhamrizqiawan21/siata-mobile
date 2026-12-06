import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/prefs/print_settings.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';

const List<String> _fontOptions = <String>['Courier New', 'CourierPrime'];
final List<String> _sizeOptions = List<String>.generate(
  19,
  (int i) => '${i + 2}',
);
const List<String> _tglOptions = <String>[
  'dd/mm/yy',
  'dd/mm/yyyy',
  'dd-mm-yy',
  'dd-mm-yyyy',
];
const List<String> _angkaOptions = <String>['#,##0', '#,##0.00'];

class SettingPrintScreen extends ConsumerStatefulWidget {
  const SettingPrintScreen({super.key, this.loadPrinters});

  /// Optional override for testing printer discovery.
  final Future<List<Printer>> Function()? loadPrinters;

  @override
  ConsumerState<SettingPrintScreen> createState() => _SettingPrintScreenState();
}

class _SettingPrintScreenState extends ConsumerState<SettingPrintScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final TextEditingController _i1Ctrl = TextEditingController();
  final TextEditingController _i2Ctrl = TextEditingController();
  final TextEditingController _m0Ctrl = TextEditingController();
  final TextEditingController _m1Ctrl = TextEditingController();
  final TextEditingController _m2Ctrl = TextEditingController();
  final List<TextEditingController> _kCtrls =
      List<TextEditingController>.generate(7, (_) => TextEditingController());
  final TextEditingController _strukAtasCtrl = TextEditingController();
  final TextEditingController _strukKiriCtrl = TextEditingController();

  String _font = PrintSettings.defaultFont;
  int _size = PrintSettings.defaultSize;
  String _tgl = PrintSettings.defaultTgl;
  String _angka = PrintSettings.defaultAngka;
  String _sekolah = PrintSettings.defaultSekolah;
  int _menu = PrintSettings.defaultMenu;

  List<Printer> _printers = const <Printer>[];
  Printer? _selectedPrinter;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final settings = await PrintSettings.load();
    List<Printer> printers = const <Printer>[];
    try {
      printers = await (widget.loadPrinters?.call() ?? Printing.listPrinters());
    } catch (_) {
      printers = const <Printer>[];
    }
    if (!mounted) return;
    _applySettings(settings);
    setState(() {
      _printers = printers;
      if (printers.isNotEmpty) {
        _selectedPrinter = printers.firstWhere(
          (Printer p) => p.isDefault,
          orElse: () => printers.first,
        );
      }
      _loaded = true;
    });
  }

  void _applySettings(PrintSettings s) {
    _font = _fontOptions.contains(s.font) ? s.font : PrintSettings.defaultFont;
    _size = s.size.clamp(2, 20);
    _tgl = _tglOptions.contains(s.tgl) ? s.tgl : PrintSettings.defaultTgl;
    _angka = _angkaOptions.contains(s.angka)
        ? s.angka
        : PrintSettings.defaultAngka;
    _sekolah = s.sekolah;
    _menu = s.menu;

    _i1Ctrl.text = '${s.i1}';
    _i2Ctrl.text = '${s.i2}';
    _m0Ctrl.text = '${s.m0}';
    _m1Ctrl.text = '${s.m1}';
    _m2Ctrl.text = '${s.m2}';
    final ks = <int>[s.k1, s.k2, s.k3, s.k4, s.k5, s.k6, s.k7];
    for (var i = 0; i < 7; i++) {
      _kCtrls[i].text = '${ks[i]}';
    }
    _strukAtasCtrl.text = '${s.strukAtas}';
    _strukKiriCtrl.text = '${s.strukKiri}';
  }

  PrintSettings _collectSettings() {
    int parseInt(TextEditingController c, int fallback) =>
        int.tryParse(c.text.trim()) ?? fallback;

    return PrintSettings(
      font: _font,
      size: _size,
      m0: parseInt(_m0Ctrl, PrintSettings.defaultM0),
      m1: parseInt(_m1Ctrl, PrintSettings.defaultM1),
      m2: parseInt(_m2Ctrl, PrintSettings.defaultM2),
      k1: parseInt(_kCtrls[0], PrintSettings.defaultK1),
      k2: parseInt(_kCtrls[1], PrintSettings.defaultK2),
      k3: parseInt(_kCtrls[2], PrintSettings.defaultK3),
      k4: parseInt(_kCtrls[3], PrintSettings.defaultK4),
      k5: parseInt(_kCtrls[4], PrintSettings.defaultK5),
      k6: parseInt(_kCtrls[5], PrintSettings.defaultK6),
      k7: parseInt(_kCtrls[6], PrintSettings.defaultK7),
      i1: parseInt(_i1Ctrl, PrintSettings.defaultI1),
      i2: parseInt(_i2Ctrl, PrintSettings.defaultI2),
      tgl: _tgl,
      angka: _angka,
      strukAtas: parseInt(_strukAtasCtrl, PrintSettings.defaultStrukAtas),
      strukKiri: parseInt(_strukKiriCtrl, PrintSettings.defaultStrukKiri),
      menu: _menu,
      sekolah: _sekolah,
    );
  }

  Future<void> _simpan() async {
    final settings = _collectSettings();
    await settings.save();
    if (!mounted) return;
    await showInfo(context, 'Setting update', 'Settingan tersimpan');
  }

  Future<void> _resetDefault() async {
    final ok = await showConfirm(
      context,
      'Reset Setting',
      'Yakin ingin reset ke settingan awal?',
    );
    if (!ok || !mounted) return;
    final defaults = await PrintSettings.resetDefaults();
    if (!mounted) return;
    setState(() => _applySettings(defaults));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _i1Ctrl.dispose();
    _i2Ctrl.dispose();
    _m0Ctrl.dispose();
    _m1Ctrl.dispose();
    _m2Ctrl.dispose();
    for (final c in _kCtrls) {
      c.dispose();
    }
    _strukAtasCtrl.dispose();
    _strukKiriCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return Scaffold(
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
              'Setting Print Out',
              style: SiataTypography.xl.copyWith(color: tokens.text),
            ),
            Text(
              'Operasional / Pengaturan',
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: tokens.primary,
          unselectedLabelColor: tokens.textMuted,
          indicatorColor: tokens.primary,
          dividerColor: tokens.border,
          tabs: const <Widget>[
            Tab(text: 'Printer'),
            Tab(text: 'Identitas'),
            Tab(text: 'Transaksi Tabungan'),
            Tab(text: 'Struk'),
          ],
        ),
      ),
      body: !_loaded
          ? const Padding(
              padding: EdgeInsets.all(SiataSpacing.s4),
              child: SiataStateView(
                kind: SiataEmptyKind.loading,
                title: 'Memuat pengaturan cetak...',
              ),
            )
          : EnterNextForm(
              onSubmit: _simpan,
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: <Widget>[
                        _buildPrinterTab(),
                        _buildIdentitasTab(),
                        _buildTransaksiTab(),
                        _buildStrukTab(),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.card,
                      border: Border(top: BorderSide(color: tokens.border)),
                    ),
                    padding: const EdgeInsets.all(SiataSpacing.s3),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: SiataButton(
                              label: 'Simpan',
                              icon: Icons.save_outlined,
                              onPressed: _simpan,
                            ),
                          ),
                          const SizedBox(width: SiataSpacing.s2),
                          Expanded(
                            child: SiataButton(
                              label: 'Default',
                              variant: SiataButtonVariant.secondary,
                              icon: Icons.restore_rounded,
                              onPressed: _resetDefault,
                            ),
                          ),
                          const SizedBox(width: SiataSpacing.s2),
                          Expanded(
                            child: SiataButton(
                              label: 'Close',
                              variant: SiataButtonVariant.ghost,
                              icon: Icons.close_rounded,
                              onPressed: () => context.pop(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPrinterTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Printer Setting',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 12),
                if (_printers.isNotEmpty) ...<Widget>[
                  const Text('Jenis Printer'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<Printer>(
                    initialValue: _selectedPrinter,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _printers
                        .map(
                          (Printer p) => DropdownMenuItem<Printer>(
                            value: p,
                            child: Text(p.name),
                          ),
                        )
                        .toList(),
                    onChanged: (Printer? p) async {
                      if (p == null) return;
                      setState(() => _selectedPrinter = p);
                      await showInfo(
                        context,
                        'Default Printer',
                        'Default Printer Telah Diganti Ke ${p.name}',
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                const Text(
                  'Aplikasi SIATA otomatis mencetak data menggunakan printer Merk dan Type diatas ',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentitasTab() {
    final i1Val = (int.tryParse(_i1Ctrl.text.trim()) ?? 0).clamp(0, 40);
    final i2Val = (int.tryParse(_i2Ctrl.text.trim()) ?? 0).clamp(0, 12);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Identitas ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: NumberField(
                        controller: _i1Ctrl,
                        decoration: const InputDecoration(
                          labelText: 'I1',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumberField(
                        controller: _i2Ctrl,
                        decoration: const InputDecoration(
                          labelText: 'I2',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    12 + i1Val * 4.0,
                    12 + i2Val * 6.0,
                    12,
                    12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'No. Rek : 10102015',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'AURA MAULIDIA - <V>',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'PAMANUKAN - SUBANG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'MIS AL-MARKAZ ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransaksiTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Font dan Format',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _font,
                        decoration: const InputDecoration(
                          labelText: 'Huruf',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _fontOptions
                            .map(
                              (String f) => DropdownMenuItem<String>(
                                value: f,
                                child: Text(f),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setState(() => _font = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: '$_size',
                        decoration: const InputDecoration(
                          labelText: 'Ukuran',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _sizeOptions
                            .map(
                              (String s) => DropdownMenuItem<String>(
                                value: s,
                                child: Text(s),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          final parsed = int.tryParse(v ?? '');
                          if (parsed != null) setState(() => _size = parsed);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _tgl,
                        decoration: const InputDecoration(
                          labelText: 'Format Tanggal',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _tglOptions
                            .map(
                              (String t) => DropdownMenuItem<String>(
                                value: t,
                                child: Text(t),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setState(() => _tgl = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _angka,
                        decoration: const InputDecoration(
                          labelText: 'Format Angka',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _angkaOptions
                            .map(
                              (String a) => DropdownMenuItem<String>(
                                value: a,
                                child: Text(a),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setState(() => _angka = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Margin',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 10),
                _marginRow(
                  controller: _m0Ctrl,
                  label: 'Atas',
                  hint: '(Baris pertama print transaksi dari atas kertas)',
                ),
                const SizedBox(height: 8),
                _marginRow(
                  controller: _m2Ctrl,
                  label: 'Bawah',
                  hint: '(Batas nomor baris terakhir)',
                ),
                const SizedBox(height: 8),
                _marginRow(
                  controller: _m1Ctrl,
                  label: 'Tengah',
                  hint: '(Khusus BUKU tabungan yang tengahnya terdapat jahitan/stapler agar tidak tercetak printer)',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  color: const Color(0xFFC00000),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: const Text(
                    'Setting Cetak Transaksi',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.grey.shade100,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('01', style: TextStyle(color: Colors.black)),
                      Text('10/10/2015', style: TextStyle(color: Colors.black)),
                      Text('1', style: TextStyle(color: Colors.black)),
                      Text('100000', style: TextStyle(color: Colors.black)),
                      Text('-', style: TextStyle(color: Colors.black)),
                      Text('100000', style: TextStyle(color: Colors.black)),
                      Text('TELLER', style: TextStyle(color: Colors.black)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(7, (int i) {
                    return SizedBox(
                      width: 80,
                      child: NumberField(
                        controller: _kCtrls[i],
                        decoration: InputDecoration(
                          labelText: 'K${i + 1}',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _marginRow({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 90,
          child: NumberField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(hint, style: const TextStyle(fontSize: 12))),
      ],
    );
  }

  Widget _buildStrukTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Margin',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 10),
                NumberField(
                  controller: _strukAtasCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Margin Atas',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 10),
                NumberField(
                  controller: _strukKiriCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Margin Kiri',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Keterangan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 6),
                Text('Gunakan untuk mengatur letak Print Struk pada Tabungan'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
