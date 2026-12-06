import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../db/app_database.dart';
import '../prefs/theme_mode_pref.dart';
import 'aura_themes.dart';
import 'design_tokens.dart';

/// Factory seed colour values written in `seedDatabase` (`ARCHITECTURE §4.3`).
///
/// Legacy mapping policy (F11):
/// - If `SETTING` still matches these untouched factory seed values (or fields
///   are null), the selected skin (`Garuda` or `Aura-1..14`) + light/dark mode
///   drives the palette.
/// - If any legacy colour column (`BGCOLOR`, `GRACOLOR`, `FORECOLOR`,
///   `FORMCOLOR`, `TABWARNA1`, `TABWARNA2`, `TABHURUF`) differs from its factory
///   seed value, the user explicitly customised colours via `TampilanPanel` and
///   all custom colours are preserved without being overwritten.
/// - `onPrimary` (foreground over `bgColor`/`graColor` gradient headers) is
///   always kept separate from `onSurface` (text over `formColor`/cards) so
///   white gradient text never becomes white-on-white over light card surfaces.
abstract final class LegacySettingDefaults {
  static const int bgColor = 0xFF000000;
  static const int graColor = 0xFF8000FF;
  static const int foreColor = 0xFFFFFFFF;
  static const int formColor = 0xFF0F0F0F;
  static const int tabWarna1 = 0xFFC0C0C0;
  static const int tabWarna2 = 0xFF808080;
  static const int tabHuruf = 0xFF000000;
}

bool hasCustomLegacyColors(SettingRow? row) {
  if (row == null) return false;
  return (row.bgColor != null &&
          row.bgColor != LegacySettingDefaults.bgColor) ||
      (row.graColor != null &&
          row.graColor != LegacySettingDefaults.graColor) ||
      (row.foreColor != null &&
          row.foreColor != LegacySettingDefaults.foreColor) ||
      (row.formColor != null &&
          row.formColor != LegacySettingDefaults.formColor) ||
      (row.tabWarna1 != null &&
          row.tabWarna1 != LegacySettingDefaults.tabWarna1) ||
      (row.tabWarna2 != null &&
          row.tabWarna2 != LegacySettingDefaults.tabWarna2) ||
      (row.tabHuruf != null && row.tabHuruf != LegacySettingDefaults.tabHuruf);
}

Color _contrastTextOn(Color background, Color preferred) {
  final bgDark = background.computeLuminance() < 0.45;
  final fgDark = preferred.computeLuminance() < 0.45;
  if (bgDark != fgDark &&
      (background.computeLuminance() - preferred.computeLuminance()).abs() >
          0.2) {
    return preferred;
  }
  return bgDark ? const Color(0xFFF3F4F6) : const Color(0xFF202938);
}

/// SETTING-driven colours (`ARCHITECTURE §9`) + separated `onPrimary`/`onSurface`.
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
    this.onPrimary = const Color(0xFFFFFFFF),
    this.onSurface = const Color(0xFF202938),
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

  /// Foreground colour over gradient/primary headers (`bgColor -> graColor`).
  final Color onPrimary;

  /// Foreground colour over `formColor` and surface cards.
  final Color onSurface;

  static SiataColors fromSetting(
    SettingRow? row,
    AuraTheme aura, {
    Brightness brightness = Brightness.light,
  }) {
    final isDark = brightness == Brightness.dark;
    final tokens = isDark ? SiataTokens.dark : SiataTokens.light;
    final graMode = row?.graMode ?? 2;

    if (hasCustomLegacyColors(row)) {
      final r = row!;
      final bg = r.bgColor != null ? Color(r.bgColor!) : aura.primary;
      final gra = r.graColor != null ? Color(r.graColor!) : aura.gradientEnd;
      final fore = r.foreColor != null ? Color(r.foreColor!) : tokens.onPrimary;
      final form = r.formColor != null ? Color(r.formColor!) : tokens.bg;
      return SiataColors(
        bgColor: bg,
        graColor: gra,
        graMode: graMode,
        foreColor: fore,
        formColor: form,
        tabWarna1: r.tabWarna1 != null ? Color(r.tabWarna1!) : tokens.card,
        tabWarna2: r.tabWarna2 != null
            ? Color(r.tabWarna2!)
            : tokens.cardSubtle,
        tabHuruf: r.tabHuruf != null ? Color(r.tabHuruf!) : tokens.text,
        onPrimary: _contrastTextOn(bg, fore),
        onSurface: _contrastTextOn(form, fore),
      );
    }

    if (aura.name == defaultSkin) {
      return SiataColors(
        bgColor: tokens.primary,
        graColor: isDark ? const Color(0xFF991B2C) : tokens.primaryActive,
        graMode: graMode,
        foreColor: tokens.onPrimary,
        formColor: tokens.bg,
        tabWarna1: tokens.card,
        tabWarna2: tokens.cardSubtle,
        tabHuruf: tokens.text,
        onPrimary: tokens.onPrimary,
        onSurface: tokens.text,
      );
    }

    final form = isDark
        ? Color.lerp(aura.primary, SiataTokens.dark.bg, 0.88)!
        : aura.surface;
    final onSurf = isDark ? SiataTokens.dark.text : aura.onSurface;
    return SiataColors(
      bgColor: aura.primary,
      graColor: aura.gradientEnd,
      graMode: graMode,
      foreColor: Colors.white,
      formColor: form,
      tabWarna1: isDark ? SiataTokens.dark.card : Colors.white,
      tabWarna2: isDark ? SiataTokens.dark.cardSubtle : aura.surface,
      tabHuruf: onSurf,
      onPrimary: Colors.white,
      onSurface: onSurf,
    );
  }

  /// Colours used when no theme extension is installed (e.g. isolated tests).
  static SiataColors get fallback =>
      SiataColors.fromSetting(null, auraByName(defaultSkin));

  static SiataColors of(BuildContext context) {
    final ext = Theme.of(context).extension<SiataColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark
        ? SiataColors.fromSetting(
            null,
            auraByName(defaultSkin),
            brightness: Brightness.dark,
          )
        : fallback;
  }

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
    Color? onPrimary,
    Color? onSurface,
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
      onPrimary: onPrimary ?? this.onPrimary,
      onSurface: onSurface ?? this.onSurface,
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
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
    );
  }
}

SiataTokens _resolveTokens(
  SettingRow? row,
  AuraTheme aura,
  SiataColors colors,
  Brightness effectiveBrightness,
) {
  final base = effectiveBrightness == Brightness.dark
      ? SiataTokens.dark
      : SiataTokens.light;
  final primary = hasCustomLegacyColors(row)
      ? colors.bgColor
      : (aura.name == defaultSkin ? base.primary : aura.primary);
  final primaryActive = hasCustomLegacyColors(row)
      ? colors.graColor
      : (aura.name == defaultSkin ? base.primaryActive : aura.gradientEnd);
  return base.copyWith(
    bg: colors.formColor,
    primary: primary,
    primaryHover: Color.lerp(primary, Colors.black, 0.12)!,
    primaryActive: primaryActive,
    primarySoft: Color.lerp(base.card, primary, base.isDark ? 0.22 : 0.08)!,
    borderFocus: primary,
    onPrimary: colors.onPrimary,
    text: colors.onSurface,
    textMuted: base.isDark
        ? Color.lerp(colors.onSurface, Colors.black, 0.22)!
        : Color.lerp(colors.onSurface, Colors.white, 0.28)!,
  );
}

/// Builds the app [ThemeData] from the SKIN preset, light/dark mode, and any
/// custom `SETTING` colour overrides.
ThemeData buildAppTheme(
  SettingRow? row, {
  Brightness brightness = Brightness.light,
}) {
  final aura = auraByName(row?.skin);
  final colors = SiataColors.fromSetting(row, aura, brightness: brightness);
  final effectiveBrightness = hasCustomLegacyColors(row)
      ? (colors.formColor.computeLuminance() < 0.5
            ? Brightness.dark
            : Brightness.light)
      : brightness;
  final tokens = _resolveTokens(row, aura, colors, effectiveBrightness);

  final scheme =
      ColorScheme.fromSeed(
        seedColor: tokens.primary,
        brightness: effectiveBrightness,
      ).copyWith(
        primary: tokens.primary,
        onPrimary: tokens.onPrimary,
        surface: tokens.card,
        onSurface: tokens.text,
        error: tokens.danger,
        onError: Colors.white,
        outline: tokens.border,
      );

  final textTheme = SiataTypography.buildTextTheme(
    tokens.text,
    tokens.textMuted,
  );

  final controlRadius = BorderRadius.circular(SiataRadius.control);
  final cardRadius = BorderRadius.circular(SiataRadius.card);

  return ThemeData(
    useMaterial3: true,
    fontFamily: SiataTypography.fontFamily,
    brightness: effectiveBrightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.bg,
    textTheme: textTheme,
    dividerTheme: DividerThemeData(
      color: tokens.border,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: tokens.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: BorderSide(color: tokens.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SiataRadius.dialog),
        side: BorderSide(color: tokens.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.borderFocus, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.danger, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.danger, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: tokens.border),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.card,
      foregroundColor: tokens.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: SiataTypography.lg.copyWith(color: tokens.text),
    ),
    extensions: <ThemeExtension<dynamic>>[colors, tokens],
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

final Provider<ThemeData> lightThemeProvider = Provider<ThemeData>(
  (Ref ref) => buildAppTheme(
    ref.watch(settingRowProvider).value,
    brightness: Brightness.light,
  ),
);

final Provider<ThemeData> darkThemeProvider = Provider<ThemeData>(
  (Ref ref) => buildAppTheme(
    ref.watch(settingRowProvider).value,
    brightness: Brightness.dark,
  ),
);

final Provider<ThemeData> themeProvider = Provider<ThemeData>((Ref ref) {
  final mode = ref.watch(themeModeProvider);
  final brightness = mode == ThemeMode.dark
      ? Brightness.dark
      : Brightness.light;
  return buildAppTheme(
    ref.watch(settingRowProvider).value,
    brightness: brightness,
  );
});
