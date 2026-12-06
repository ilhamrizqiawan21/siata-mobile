import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import 'calculator_sheet.dart';
import 'home_menu.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: menuTabs.length,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    PrintSettings.load().then((PrintSettings s) {
      if (mounted && s.menu >= 0 && s.menu < menuTabs.length) {
        _tabs.index = s.menu;
      }
      // Listen only after the stored index is applied.
      _tabs.addListener(_saveIndex);
    });
  }

  Future<void> _saveIndex() async {
    if (_tabs.indexIsChanging) return;
    final s = await PrintSettings.load();
    if (s.menu != _tabs.index) await s.copyWith(menu: _tabs.index).save();
  }

  @override
  void dispose() {
    _tabs.removeListener(_saveIndex);
    _tabs.dispose();
    super.dispose();
  }

  void _open(MenuItem item) {
    if (item.route == null) {
      showCalculator(context);
    } else {
      context.push(item.route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final SettingRow? row = ref.watch(settingRowProvider).value;
    final teller = ref.watch(sessionProvider).teller ?? '';
    final instansi = row?.instansi ?? '';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          context.push('/exit');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: colors.foreColor,
          flexibleSpace: const GradientHeader(height: double.infinity),
          title: Text('$instansi [SIATA Garuda]'),
          bottom: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: colors.foreColor,
            unselectedLabelColor: colors.foreColor.withValues(alpha: 0.7),
            indicatorColor: colors.foreColor,
            tabs: <Widget>[for (final t in menuTabs) Tab(text: t.title)],
          ),
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ColoredBox(color: colors.formColor),
                  Center(
                    child: IgnorePointer(
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints box) {
                          final w = (box.maxWidth * 0.7).clamp(0.0, 420.0);
                          return Opacity(
                            opacity: 0.15,
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.matrix(<double>[
                                1,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                                0,
                                0.2126 * 4,
                                0.7152 * 4,
                                0.0722 * 4,
                                0,
                                -1.15 * 255,
                              ]),
                              child: _logo(row?.logo ?? '', w),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  TabBarView(
                    controller: _tabs,
                    children: <Widget>[
                      for (final t in menuTabs) _TabPage(tab: t, onOpen: _open),
                    ],
                  ),
                ],
              ),
            ),
            _Footer(teller: teller),
          ],
        ),
      ),
    );
  }

  Widget _logo(String path, double width) {
    if (path.isNotEmpty && File(path).existsSync()) {
      return Image.file(File(path), width: width, fit: BoxFit.fitWidth);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(width * 0.14),
      child: Image.asset(
        'assets/images/LOGO SIATA.jpg',
        width: width,
        fit: BoxFit.fitWidth,
        errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
            const SizedBox.shrink(),
      ),
    );
  }
}

class _TabPage extends StatelessWidget {
  const _TabPage({required this.tab, required this.onOpen});

  final MenuTab tab;
  final void Function(MenuItem) onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final columns = MediaQuery.sizeOf(context).width < 600 ? 3 : 6;
    return ListView(
      padding: const EdgeInsets.all(8),
      children: <Widget>[
        for (final cat in tab.categories) ...<Widget>[
          GradientHeader(title: cat.title, height: 32),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: <Widget>[
              for (final item in cat.items)
                _MenuTile(item: item, colors: colors, onOpen: onOpen),
            ],
          ),
        ],
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.item,
    required this.colors,
    required this.onOpen,
  });

  final MenuItem item;
  final SiataColors colors;
  final void Function(MenuItem) onOpen;

  @override
  Widget build(BuildContext context) {
    Widget tile = InkWell(
      onTap: () => onOpen(item),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(item.icon, size: 36, color: colors.foreColor),
            const SizedBox(height: 6),
            Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.foreColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
    if (item.tooltip != null) {
      tile = Tooltip(
        message: item.tooltip!,
        triggerMode: TooltipTriggerMode.longPress,
        child: tile,
      );
    }
    return tile;
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.teller});

  final String teller;

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final style = TextStyle(color: colors.foreColor, fontSize: 13);
    return SafeArea(
      top: false,
      child: Container(
        height: 32,
        decoration: BoxDecoration(gradient: colors.gradient()),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _Marquee(text: 'SIATA GARUDA', style: style),
            ),
            const SizedBox(width: 12),
            Text('Teller: $teller', style: style),
          ],
        ),
      ),
    );
  }
}

class _Marquee extends StatefulWidget {
  const _Marquee({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final textW = painter.width + 24;
    return ClipRect(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final travel = (box.maxWidth - textW).clamp(0.0, double.infinity);
          return AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? child) {
              final dx = _c.value * travel;
              return Stack(
                children: <Widget>[
                  Positioned(
                    left: dx,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.text,
                          style: widget.style,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
