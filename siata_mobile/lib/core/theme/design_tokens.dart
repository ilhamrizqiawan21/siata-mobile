import 'package:material_ui/material_ui.dart';

/// Spacing scale (multiples of 4dp, exact from design-tokens.json).
abstract final class SiataSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
}

/// Border radii matching the Garuda visual specification (design-tokens.json).
abstract final class SiataRadius {
  static const double control = 6;
  static const double card = 8;
  static const double dialog = 8;
  static const double pill = 999;
}

/// Minimum touch targets & icon sizing rules (design-tokens.json).
abstract final class SiataSizes {
  static const double touchTarget = 48;
  static const double icon = 24;
  static const double iconInButton = 20;
  static const double iconStroke = 1.75;
  static const double compactButtonHeight = 40;
}

/// Responsive layout breakpoints (HANDOFF-GEMINI.txt §6).
abstract final class SiataBreakpoints {
  static const double compactMax = 600;
  static const double expandedMin = 840;
  static const double formMaxWidth = 560;
  static const double authMaxWidth = 440;

  static bool isCompact(double width) => width < compactMax;
  static bool isMedium(double width) =>
      width >= compactMax && width < expandedMin;
  static bool isExpanded(double width) => width >= expandedMin;
}

/// Motion timings respecting system reduced-motion setting.
abstract final class SiataMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOutCubic;

  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, [Duration base = fast]) =>
      isReduced(context) ? Duration.zero : base;
}

/// Typography tokens anchored to bundled `PlusJakartaSans` variable font
/// (weights 400..700 + tabular figures for amounts/tables).
abstract final class SiataTypography {
  static const String fontFamily = 'PlusJakartaSans';

  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle xs = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle sm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle base = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle lg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle xl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle display2xl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle kpi = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w700,
    fontFeatures: tabularFeatures,
  );

  static TextTheme buildTextTheme(Color textColor, Color mutedColor) {
    return TextTheme(
      displaySmall: display2xl.copyWith(color: textColor),
      headlineMedium: xl.copyWith(color: textColor),
      headlineSmall: lg.copyWith(color: textColor),
      titleLarge: xl.copyWith(color: textColor),
      titleMedium: base.copyWith(color: textColor, fontWeight: FontWeight.w600),
      titleSmall: sm.copyWith(color: textColor, fontWeight: FontWeight.w600),
      bodyLarge: base.copyWith(color: textColor),
      bodyMedium: sm.copyWith(color: textColor),
      bodySmall: xs.copyWith(color: mutedColor),
      labelLarge: sm.copyWith(color: textColor, fontWeight: FontWeight.w600),
      labelMedium: xs.copyWith(color: textColor, fontWeight: FontWeight.w600),
      labelSmall: xs.copyWith(color: mutedColor, fontWeight: FontWeight.w500),
    );
  }
}

/// Semantic Garuda palette tokens (Light & Dark) exposed via ThemeExtension.
class SiataTokens extends ThemeExtension<SiataTokens> {
  const SiataTokens({
    required this.isDark,
    required this.bg,
    required this.card,
    required this.cardSubtle,
    required this.surfaceHover,
    required this.surfacePressed,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primarySoft,
    required this.accent,
    required this.onPrimary,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.border,
    required this.borderFocus,
    required this.disabledBg,
    required this.disabledText,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.catSetoranBg,
    required this.catSetoranFg,
    required this.catPenarikanBg,
    required this.catPenarikanFg,
    required this.catSaldoBg,
    required this.catSaldoFg,
    required this.catPinjamanBg,
    required this.catPinjamanFg,
  });

  final bool isDark;
  final Color bg;
  final Color card;
  final Color cardSubtle;
  final Color surfaceHover;
  final Color surfacePressed;
  final Color primary;
  final Color primaryHover;
  final Color primaryActive;
  final Color primarySoft;
  final Color accent;
  final Color onPrimary;
  final Color text;
  final Color textMuted;
  final Color textSubtle;
  final Color border;
  final Color borderFocus;
  final Color disabledBg;
  final Color disabledText;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color catSetoranBg;
  final Color catSetoranFg;
  final Color catPenarikanBg;
  final Color catPenarikanFg;
  final Color catSaldoBg;
  final Color catSaldoFg;
  final Color catPinjamanBg;
  final Color catPinjamanFg;

  static const SiataTokens light = SiataTokens(
    isDark: false,
    bg: Color(0xFFF4F6F9),
    card: Color(0xFFFFFFFF),
    cardSubtle: Color(0xFFF1F5F9),
    surfaceHover: Color(0xFFEDF2F7),
    surfacePressed: Color(0xFFE2E8F0),
    primary: Color(0xFFB42336),
    primaryHover: Color(0xFF991B2C),
    primaryActive: Color(0xFF821423),
    primarySoft: Color(0xFFFDF2F4),
    accent: Color(0xFFE11D48),
    onPrimary: Color(0xFFFFFFFF),
    text: Color(0xFF202938),
    textMuted: Color(0xFF4F5A69),
    textSubtle: Color(0xFF6B7280),
    border: Color(0xFFE5E7EB),
    borderFocus: Color(0xFFB42336),
    disabledBg: Color(0xFFF3F4F6),
    disabledText: Color(0xFF9CA3AF),
    success: Color(0xFF0F8B6D),
    successSoft: Color(0xFFECFDF5),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFFFBEB),
    danger: Color(0xFFC81E32),
    dangerSoft: Color(0xFFFEF2F2),
    info: Color(0xFF1D4ED8),
    infoSoft: Color(0xFFEFF6FF),
    catSetoranBg: Color(0xFFECFDF5),
    catSetoranFg: Color(0xFF0F8B6D),
    catPenarikanBg: Color(0xFFFFF7ED),
    catPenarikanFg: Color(0xFFC2410C),
    catSaldoBg: Color(0xFFEFF6FF),
    catSaldoFg: Color(0xFF1D4ED8),
    catPinjamanBg: Color(0xFFF5F3FF),
    catPinjamanFg: Color(0xFF6D28D9),
  );

  static const SiataTokens dark = SiataTokens(
    isDark: true,
    bg: Color(0xFF0B0F17),
    card: Color(0xFF111827),
    cardSubtle: Color(0xFF161E2E),
    surfaceHover: Color(0xFF1F2937),
    surfacePressed: Color(0xFF273244),
    primary: Color(0xFFDC3B52),
    primaryHover: Color(0xFFEA4C62),
    primaryActive: Color(0xFFB42336),
    primarySoft: Color(0xFF2B141B),
    accent: Color(0xFFFB7185),
    onPrimary: Color(0xFFFFFFFF),
    text: Color(0xFFF3F4F6),
    textMuted: Color(0xFFD1D5DB),
    textSubtle: Color(0xFF9CA3AF),
    border: Color(0xFF263042),
    borderFocus: Color(0xFFDC3B52),
    disabledBg: Color(0xFF161E2E),
    disabledText: Color(0xFF6B7280),
    success: Color(0xFF34D399),
    successSoft: Color(0xFF0F2A22),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF2A2010),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF2C1418),
    info: Color(0xFF60A5FA),
    infoSoft: Color(0xFF13233E),
    catSetoranBg: Color(0xFF0F2A22),
    catSetoranFg: Color(0xFF34D399),
    catPenarikanBg: Color(0xFF2D1C10),
    catPenarikanFg: Color(0xFFFB923C),
    catSaldoBg: Color(0xFF13233E),
    catSaldoFg: Color(0xFF60A5FA),
    catPinjamanBg: Color(0xFF21183A),
    catPinjamanFg: Color(0xFFA78BFA),
  );

  static SiataTokens of(BuildContext context) {
    final ext = Theme.of(context).extension<SiataTokens>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  SiataTokens copyWith({
    bool? isDark,
    Color? bg,
    Color? card,
    Color? cardSubtle,
    Color? surfaceHover,
    Color? surfacePressed,
    Color? primary,
    Color? primaryHover,
    Color? primaryActive,
    Color? primarySoft,
    Color? accent,
    Color? onPrimary,
    Color? text,
    Color? textMuted,
    Color? textSubtle,
    Color? border,
    Color? borderFocus,
    Color? disabledBg,
    Color? disabledText,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? info,
    Color? infoSoft,
    Color? catSetoranBg,
    Color? catSetoranFg,
    Color? catPenarikanBg,
    Color? catPenarikanFg,
    Color? catSaldoBg,
    Color? catSaldoFg,
    Color? catPinjamanBg,
    Color? catPinjamanFg,
  }) {
    return SiataTokens(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      card: card ?? this.card,
      cardSubtle: cardSubtle ?? this.cardSubtle,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      surfacePressed: surfacePressed ?? this.surfacePressed,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryActive: primaryActive ?? this.primaryActive,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      onPrimary: onPrimary ?? this.onPrimary,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      border: border ?? this.border,
      borderFocus: borderFocus ?? this.borderFocus,
      disabledBg: disabledBg ?? this.disabledBg,
      disabledText: disabledText ?? this.disabledText,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      catSetoranBg: catSetoranBg ?? this.catSetoranBg,
      catSetoranFg: catSetoranFg ?? this.catSetoranFg,
      catPenarikanBg: catPenarikanBg ?? this.catPenarikanBg,
      catPenarikanFg: catPenarikanFg ?? this.catPenarikanFg,
      catSaldoBg: catSaldoBg ?? this.catSaldoBg,
      catSaldoFg: catSaldoFg ?? this.catSaldoFg,
      catPinjamanBg: catPinjamanBg ?? this.catPinjamanBg,
      catPinjamanFg: catPinjamanFg ?? this.catPinjamanFg,
    );
  }

  @override
  SiataTokens lerp(ThemeExtension<SiataTokens>? other, double t) {
    if (other is! SiataTokens) return this;
    return SiataTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardSubtle: Color.lerp(cardSubtle, other.cardSubtle, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      surfacePressed: Color.lerp(surfacePressed, other.surfacePressed, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryActive: Color.lerp(primaryActive, other.primaryActive, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      disabledBg: Color.lerp(disabledBg, other.disabledBg, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      catSetoranBg: Color.lerp(catSetoranBg, other.catSetoranBg, t)!,
      catSetoranFg: Color.lerp(catSetoranFg, other.catSetoranFg, t)!,
      catPenarikanBg: Color.lerp(catPenarikanBg, other.catPenarikanBg, t)!,
      catPenarikanFg: Color.lerp(catPenarikanFg, other.catPenarikanFg, t)!,
      catSaldoBg: Color.lerp(catSaldoBg, other.catSaldoBg, t)!,
      catSaldoFg: Color.lerp(catSaldoFg, other.catSaldoFg, t)!,
      catPinjamanBg: Color.lerp(catPinjamanBg, other.catPinjamanBg, t)!,
      catPinjamanFg: Color.lerp(catPinjamanFg, other.catPinjamanFg, t)!,
    );
  }
}
