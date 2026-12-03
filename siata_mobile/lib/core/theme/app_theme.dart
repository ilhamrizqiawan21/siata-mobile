import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../db/app_database.dart';
import 'aura_themes.dart';

/// SETTING-driven colours (ARCHITECTURE §9) exposed as a theme extension.
class SiataColors extends ThemeExtension<SiataColors> {
  const SiataColors({
    required this.bgColor,
    required this.graColor,
    required this.graMode,
    required this.foreColor,
    required this.formColor,
    required this.tabWarna1,
    required this.tabWarna2,
    required this.tabHuruf,
  });

  final Color bgColor;
  final Color graColor;

  /// 0 = L2R, 1 = R2L, 2 = T2B, 3 = B2T.
  final int graMode;
  final Color foreColor;
  final Color formColor;
  final Color tabWarna1;
  final Color tabWarna2;
  final Color tabHuruf;

  static SiataColors fromSetting(SettingRow? row, AuraTheme aura) {
    return SiataColors(
      bgColor: row?.bgColor != null ? Color(row!.bgColor!) : aura.primary,
      graColor: row?.graColor != null
          ? Color(row!.graColor!)
          : aura.gradientEnd,
      graMode: row?.graMode ?? 2,
      foreColor: row?.foreColor != null
          ? Color(row!.foreColor!)
          : const Color(0xFFFFFFFF),
      formColor: row?.formColor != null ? Color(row!.formColor!) : aura.surface,
      tabWarna1: row?.tabWarna1 != null
          ? Color(row!.tabWarna1!)
          : const Color(0xFFC0C0C0),
      tabWarna2: row?.tabWarna2 != null
          ? Color(row!.tabWarna2!)
          : const Color(0xFF808080),
      tabHuruf: row?.tabHuruf != null
          ? Color(row!.tabHuruf!)
          : const Color(0xFF000000),
    );
  }

  /// Colours used when no theme extension is installed (e.g. isolated tests).
  static SiataColors get fallback =>
      SiataColors.fromSetting(null, auraByName(defaultSkin));

  static SiataColors of(BuildContext context) =>
      Theme.of(context).extension<SiataColors>() ?? fallback;

  LinearGradient gradient() {
    late final Alignment begin;
    late final Alignment end;
    switch (graMode) {
      case 0:
        begin = Alignment.centerLeft;
        end = Alignment.centerRight;
      case 1:
        begin = Alignment.centerRight;
        end = Alignment.centerLeft;
      case 3:
        begin = Alignment.bottomCenter;
        end = Alignment.topCenter;
      default:
        begin = Alignment.topCenter;
        end = Alignment.bottomCenter;
    }
    return LinearGradient(
      begin: begin,
      end: end,
      colors: <Color>[bgColor, graColor],
    );
  }

  @override
  SiataColors copyWith({
    Color? bgColor,
    Color? graColor,
    int? graMode,
    Color? foreColor,
    Color? formColor,
    Color? tabWarna1,
    Color? tabWarna2,
    Color? tabHuruf,
  }) {
    return SiataColors(
      bgColor: bgColor ?? this.bgColor,
      graColor: graColor ?? this.graColor,
      graMode: graMode ?? this.graMode,
      foreColor: foreColor ?? this.foreColor,
      formColor: formColor ?? this.formColor,
      tabWarna1: tabWarna1 ?? this.tabWarna1,
      tabWarna2: tabWarna2 ?? this.tabWarna2,
      tabHuruf: tabHuruf ?? this.tabHuruf,
    );
  }

  @override
  SiataColors lerp(ThemeExtension<SiataColors>? other, double t) {
    if (other is! SiataColors) return this;
    return SiataColors(
      bgColor: Color.lerp(bgColor, other.bgColor, t)!,
      graColor: Color.lerp(graColor, other.graColor, t)!,
      graMode: t < 0.5 ? graMode : other.graMode,
      foreColor: Color.lerp(foreColor, other.foreColor, t)!,
      formColor: Color.lerp(formColor, other.formColor, t)!,
      tabWarna1: Color.lerp(tabWarna1, other.tabWarna1, t)!,
      tabWarna2: Color.lerp(tabWarna2, other.tabWarna2, t)!,
      tabHuruf: Color.lerp(tabHuruf, other.tabHuruf, t)!,
    );
  }
}

/// Builds the app [ThemeData] from the SKIN preset plus SETTING overrides.
ThemeData buildAppTheme(SettingRow? row) {
  final aura = auraByName(row?.skin);
  final colors = SiataColors.fromSetting(row, aura);
  final brightness = colors.formColor.computeLuminance() < 0.5
      ? Brightness.dark
      : Brightness.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: aura.primary,
        brightness: brightness,
      ).copyWith(
        primary: aura.primary,
        surface: colors.formColor,
        onSurface: colors.foreColor,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.formColor,
    extensions: <ThemeExtension<dynamic>>[colors],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: colors.foreColor,
      displayColor: colors.foreColor,
    ),
  );
}

/// The SETTING row currently in use (live, so theme changes apply at once).
final StreamProvider<SettingRow?> settingRowProvider =
    StreamProvider<SettingRow?>((Ref ref) {
      final db = ref.watch(databaseProvider);
      return db.settingDao.watchAll().map(
        (List<SettingRow> rows) => rows.isEmpty ? null : rows.first,
      );
    });

final Provider<ThemeData> themeProvider = Provider<ThemeData>(
  (Ref ref) => buildAppTheme(ref.watch(settingRowProvider).value),
);
