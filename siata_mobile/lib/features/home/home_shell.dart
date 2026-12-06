import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/prefs/theme_mode_pref.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../auth/auth_service.dart';
import '../nasabah/nasabah_screen.dart';
import '../tabungan/transaksi_screen.dart';
import 'calculator_sheet.dart';
import 'home_dashboard_service.dart';
import 'home_menu.dart';
import '../../core/widgets/upper_case_formatter.dart';

/// Main Garuda shell featuring a 5-tab bottom navigation bar (`Beranda`,
/// `Tabungan`, `Nasabah`, `Laporan`, `Menu`) backed by `IndexedStack` so tab
/// state and scroll positions are preserved across switches.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, this.initialIndex});

  final int? initialIndex;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  static const int _tabCount = 5;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != null &&
        widget.initialIndex! >= 0 &&
        widget.initialIndex! < _tabCount) {
      _tabIndex = widget.initialIndex!;
    } else {
      PrintSettings.load().then((PrintSettings s) {
        if (mounted && s.menu >= 0 && s.menu < _tabCount) {
          setState(() => _tabIndex = s.menu);
        }
      });
    }
  }

  Future<void> _selectTab(int index) async {
    if (index == _tabIndex) return;
    setState(() => _tabIndex = index);
    final s = await PrintSettings.load();
    if (s.menu != index) {
      await s.copyWith(menu: index).save();
    }
  }

  void _openMenuItem(MenuItem item) {
    if (item.route == null) {
      showCalculator(context);
      return;
    }
    if (item.route == '/tabungan') {
      _selectTab(1);
      return;
    }
    if (item.route == '/nasabah') {
      _selectTab(2);
      return;
    }
    context.push(item.route!);
  }

  Future<void> _changeTeller() async {
    final current = ref.read(sessionProvider).teller ?? '';
    final ctrl = TextEditingController(text: current);
    String? errorText;

    final updated = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setLocalState) {
            return AlertDialog(
              title: const Text('Ganti teller'),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SiataTextField(
                  label: 'Nama Teller/Petugas',
                  controller: ctrl,
                  inputFormatters: upperCaseInput,
                  autofocus: true,
                  errorText: errorText,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (String _) {
                    final res = ref
                        .read(authServiceProvider)
                        .validateTeller(ctrl.text);
                    if (res is Ok<String>) {
                      Navigator.of(ctx).pop(res.value);
                    } else if (res is Err<String>) {
                      setLocalState(() => errorText = res.pesan);
                    }
                  },
                ),
              ),
              actions: <Widget>[
                SiataButton(
                  label: 'Batal',
                  variant: SiataButtonVariant.secondary,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                SiataButton(
                  label: 'Simpan',
                  onPressed: () {
                    final res = ref
                        .read(authServiceProvider)
                        .validateTeller(ctrl.text);
                    if (res is Ok<String>) {
                      Navigator.of(ctx).pop(res.value);
                    } else if (res is Err<String>) {
                      setLocalState(() => errorText = res.pesan);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
    ctrl.dispose();

    if (updated != null && mounted) {
      await ref.read(sessionProvider.notifier).setTeller(updated);
      if (mounted) {
        await showSiataToast(
          context,
          'Teller aktif: $updated',
          tone: SiataStatusTone.success,
        );
      }
    }
  }

  Future<void> _cycleThemeMode() async {
    final cur = ref.read(themeModeProvider);
    final next = switch (cur) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await ref.read(themeModeProvider.notifier).setMode(next);
    if (mounted) {
      await showSiataToast(
        context,
        'Tema: ${ThemeModePref.label(next)}',
        tone: SiataStatusTone.info,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final setting = ref.watch(settingRowProvider).value;
    final teller = ref.watch(sessionProvider).teller ?? '';
    final themeMode = ref.watch(themeModeProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          context.push('/exit');
        }
      },
      child: Scaffold(
        backgroundColor: tokens.bg,
        body: IndexedStack(
          index: _tabIndex,
          children: <Widget>[
            _BerandaTab(
              setting: setting,
              teller: teller,
              themeMode: themeMode,
              onSelectTab: _selectTab,
              onChangeTeller: _changeTeller,
              onCycleThemeMode: _cycleThemeMode,
            ),
            const TransaksiScreen(),
            const NasabahScreen(),
            _LaporanTab(onOpenItem: _openMenuItem),
            _MenuTab(
              teller: teller,
              onChangeTeller: _changeTeller,
              onOpenItem: _openMenuItem,
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.card,
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          child: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: _selectTab,
            backgroundColor: tokens.card,
            indicatorColor: tokens.primarySoft,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: tokens.textMuted),
                selectedIcon: Icon(Icons.home_rounded, color: tokens.primary),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: tokens.textMuted,
                ),
                selectedIcon: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: tokens.primary,
                ),
                label: 'Tabungan',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline, color: tokens.textMuted),
                selectedIcon: Icon(Icons.people_rounded, color: tokens.primary),
                label: 'Nasabah',
              ),
              NavigationDestination(
                icon: Icon(Icons.description_outlined, color: tokens.textMuted),
                selectedIcon: Icon(
                  Icons.description_rounded,
                  color: tokens.primary,
                ),
                label: 'Laporan',
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined, color: tokens.textMuted),
                selectedIcon: Icon(
                  Icons.grid_view_rounded,
                  color: tokens.primary,
                ),
                label: 'Menu',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BerandaTab extends ConsumerWidget {
  const _BerandaTab({
    required this.setting,
    required this.teller,
    required this.themeMode,
    required this.onSelectTab,
    required this.onChangeTeller,
    required this.onCycleThemeMode,
  });

  final SettingRow? setting;
  final String teller;
  final ThemeMode themeMode;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onChangeTeller;
  final VoidCallback onCycleThemeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = SiataTokens.of(context);
    final data = ref.watch(homeDashboardProvider);
    final instansi = (setting?.instansi ?? '').trim().isNotEmpty
        ? setting!.instansi
        : 'SIATA';
    final now = DateTime.now();
    final greeting = _greetingForHour(now.hour, teller);
    final themeIcon = switch (themeMode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return AppScaffold(
      title: 'SIATA Garuda',
      subtitle: '$instansi · ${fmtTglPanjang(now)}',
      showBackButton: false,
      leading: Padding(
        padding: const EdgeInsets.only(left: SiataSpacing.s3),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SiataRadius.control),
            child: _AppLogo(path: setting?.logo ?? '', size: 32),
          ),
        ),
      ),
      actions: <Widget>[
        IconButton(
          tooltip: 'Mode tema: ${ThemeModePref.label(themeMode)}',
          icon: Icon(themeIcon, color: tokens.text),
          onPressed: onCycleThemeMode,
        ),
      ],
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final isExpanded = SiataBreakpoints.isExpanded(box.maxWidth);
          final maxWidth = isExpanded ? 1040.0 : 640.0;

          final summaryColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: SiataSpacing.s2,
                runSpacing: SiataSpacing.s2,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    greeting,
                    style: SiataTypography.lg.copyWith(color: tokens.text),
                  ),
                  InkWell(
                    onTap: onChangeTeller,
                    borderRadius: BorderRadius.circular(SiataRadius.control),
                    child: Tooltip(
                      message: 'Ketuk untuk ganti teller',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SiataSpacing.s2 + 2,
                          vertical: SiataSpacing.s1 + 2,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.primarySoft,
                          borderRadius: BorderRadius.circular(
                            SiataRadius.control,
                          ),
                          border: Border.all(
                            color: tokens.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                              color: tokens.primary,
                            ),
                            const SizedBox(width: SiataSpacing.s1),
                            Text(
                              'Teller: $teller',
                              style: SiataTypography.xs.copyWith(
                                color: tokens.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SiataSpacing.s4),
              SiataBalanceCard(
                label: 'Total tabungan',
                value: 'Rp ${fmtRp(data.totalSaldo)}',
                subtitle:
                    '${data.nasabahCount} nasabah · ${data.kelasCount} kelas',
              ),
              const SizedBox(height: SiataSpacing.s4),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Transaksi hari ini',
                      style: SiataTypography.sm.copyWith(
                        color: tokens.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/laporan/harian'),
                    style: TextButton.styleFrom(
                      foregroundColor: tokens.primary,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SiataSpacing.s2,
                      ),
                    ),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: SiataSpacing.s2),
              Row(
                children: <Widget>[
                  Expanded(
                    child: SiataMetricTile(
                      label: 'Setoran',
                      value: 'Rp ${fmtRp(data.todaySetoran)}',
                      icon: Icons.south_west_rounded,
                      tint: SiataCategoryTint.setoran,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                  const SizedBox(width: SiataSpacing.s3),
                  Expanded(
                    child: SiataMetricTile(
                      label: 'Penarikan',
                      value: 'Rp ${fmtRp(data.todayPenarikan)}',
                      icon: Icons.north_east_rounded,
                      tint: SiataCategoryTint.penarikan,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SiataSpacing.s4),
              SiataButton(
                label: 'Transaksi Tabungan',
                icon: Icons.add_rounded,
                fullWidth: true,
                onPressed: () => onSelectTab(1),
              ),
              const SizedBox(height: SiataSpacing.s5),
              Text(
                'Akses cepat',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              SiataSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    SiataMenuTile(
                      title: 'Data Nasabah',
                      subtitle: 'Kelola rekening dan kelas',
                      icon: Icons.people_outline_rounded,
                      tint: SiataCategoryTint.saldo,
                      onTap: () => onSelectTab(2),
                    ),
                    const Divider(),
                    SiataMenuTile(
                      title: 'Transaksi Bank',
                      subtitle: 'Setoran, penarikan, dan biaya',
                      icon: Icons.account_balance_outlined,
                      tint: SiataCategoryTint.setoran,
                      onTap: () => context.push('/bank'),
                    ),
                    const Divider(),
                    SiataMenuTile(
                      title: 'Pinjaman',
                      subtitle: 'Peminjam dan pembayaran',
                      icon: Icons.request_quote_outlined,
                      tint: SiataCategoryTint.pinjaman,
                      onTap: () => context.push('/pinjaman'),
                    ),
                  ],
                ),
              ),
            ],
          );

          final activityColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Aktivitas terakhir',
                style: SiataTypography.sm.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              if (data.recentActivities.isEmpty)
                const SiataStateView(
                  kind: SiataEmptyKind.empty,
                  title: 'Belum ada transaksi tabungan',
                  message: 'Transaksi setoran atau penarikan terbaru akan muncul di sini.',
                )
              else
                SiataSectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      for (
                        var i = 0;
                        i < data.recentActivities.length;
                        i++
                      ) ...<Widget>[
                        if (i > 0) const Divider(),
                        _ActivityRow(item: data.recentActivities[i]),
                      ],
                    ],
                  ),
                ),
            ],
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: isExpanded
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 6, child: summaryColumn),
                          const SizedBox(width: SiataSpacing.s6),
                          Expanded(flex: 5, child: activityColumn),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          summaryColumn,
                          const SizedBox(height: SiataSpacing.s5),
                          activityColumn,
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  static String _greetingForHour(int hour, String teller) {
    final name = teller.trim().isEmpty ? 'Petugas' : teller.trim();
    if (hour < 11) return 'Selamat pagi, $name';
    if (hour < 15) return 'Selamat siang, $name';
    if (hour < 18) return 'Selamat sore, $name';
    return 'Selamat malam, $name';
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final HomeActivityItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final isInflow = item.isInflow;
    final bg = isInflow ? tokens.catSetoranBg : tokens.catPenarikanBg;
    final fg = isInflow ? tokens.catSetoranFg : tokens.catPenarikanFg;

    final parsedDate = DateTime.tryParse(item.isoTanggal);
    final dateText = parsedDate != null
        ? fmtTgl(parsedDate, 'dd/mm/yyyy')
        : item.isoTanggal;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SiataSpacing.s4,
        vertical: SiataSpacing.s3,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(SiataRadius.control),
            ),
            alignment: Alignment.center,
            child: Icon(
              isInflow ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18,
              color: fg,
            ),
          ),
          const SizedBox(width: SiataSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${item.shortLabel} · ${item.nama}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SiataTypography.sm.copyWith(
                    color: tokens.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$dateText · ${item.urut}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: SiataSpacing.s2),
          Text(
            'Rp ${fmtRp(item.jumlah)}',
            style: SiataTypography.sm.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontFeatures: SiataTypography.tabularFeatures,
            ),
          ),
        ],
      ),
    );
  }
}

class _LaporanTab extends StatelessWidget {
  const _LaporanTab({required this.onOpenItem});

  final void Function(MenuItem item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'Laporan',
      subtitle: 'Operasional / Laporan',
      showBackButton: false,
      maxBodyWidth: 840,
      body: ListView(
        padding: const EdgeInsets.all(SiataSpacing.s4),
        children: <Widget>[
          for (final cat in laporanCategories) ...<Widget>[
            Text(
              cat.title,
              style: SiataTypography.sm.copyWith(
                color: tokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SiataSpacing.s2),
            SiataSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (var i = 0; i < cat.items.length; i++) ...<Widget>[
                    if (i > 0) const Divider(),
                    SiataMenuTile(
                      title: cat.items[i].label,
                      icon: cat.items[i].icon,
                      tooltip: cat.items[i].tooltip,
                      tint: cat.items[i].tint,
                      onTap: () => onOpenItem(cat.items[i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s4),
          ],
        ],
      ),
    );
  }
}

class _MenuTab extends StatelessWidget {
  const _MenuTab({
    required this.teller,
    required this.onChangeTeller,
    required this.onOpenItem,
  });

  final String teller;
  final VoidCallback onChangeTeller;
  final void Function(MenuItem item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'Menu',
      subtitle: 'Operasional / Menu',
      showBackButton: false,
      maxBodyWidth: 1040,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final isWide = SiataBreakpoints.isExpanded(box.maxWidth);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SiataSectionCard(
                  padding: EdgeInsets.zero,
                  onTap: onChangeTeller,
                  child: Padding(
                    padding: const EdgeInsets.all(SiataSpacing.s4),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: tokens.primarySoft,
                            borderRadius: BorderRadius.circular(
                              SiataRadius.control,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: tokens.primary,
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                teller.isEmpty ? 'Petugas' : teller,
                                style: SiataTypography.base.copyWith(
                                  color: tokens.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Teller aktif · Ketuk untuk ganti',
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.swap_horiz_rounded, color: tokens.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: SiataSpacing.s5),
                if (isWide)
                  _WideMenuGrid(onOpenItem: onOpenItem)
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final cat in menuCategories) ...<Widget>[
                        _CategorySection(cat: cat, onOpenItem: onOpenItem),
                        const SizedBox(height: SiataSpacing.s4),
                      ],
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WideMenuGrid extends StatelessWidget {
  const _WideMenuGrid({required this.onOpenItem});

  final void Function(MenuItem item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final left = <MenuCategory>[];
    final right = <MenuCategory>[];
    for (var i = 0; i < menuCategories.length; i++) {
      if (i.isEven) {
        left.add(menuCategories[i]);
      } else {
        right.add(menuCategories[i]);
      }
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final cat in left) ...<Widget>[
                _CategorySection(cat: cat, onOpenItem: onOpenItem),
                const SizedBox(height: SiataSpacing.s4),
              ],
            ],
          ),
        ),
        const SizedBox(width: SiataSpacing.s5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final cat in right) ...<Widget>[
                _CategorySection(cat: cat, onOpenItem: onOpenItem),
                const SizedBox(height: SiataSpacing.s4),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.cat, required this.onOpenItem});

  final MenuCategory cat;
  final void Function(MenuItem item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          cat.title,
          style: SiataTypography.sm.copyWith(
            color: tokens.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: SiataSpacing.s2),
        SiataSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < cat.items.length; i++) ...<Widget>[
                if (i > 0) const Divider(),
                SiataMenuTile(
                  title: cat.items[i].label,
                  icon: cat.items[i].icon,
                  tooltip: cat.items[i].tooltip,
                  tint: cat.items[i].tint,
                  onTap: () => onOpenItem(cat.items[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo({required this.path, required this.size});

  final String path;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (path.isNotEmpty && File(path).existsSync()) {
      return Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      'assets/images/LOGO SIATA.jpg',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
          SizedBox(width: size, height: size),
    );
  }
}
