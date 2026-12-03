import 'package:material_ui/material_ui.dart';

class AuraTheme {
  const AuraTheme({
    required this.name,
    required this.primary,
    required this.gradientEnd,
    required this.surface,
    required this.onSurface,
  });

  final String name;
  final Color primary;
  final Color gradientEnd;
  final Color surface;
  final Color onSurface;
}

// TODO(spec): the original Aura-N.skn files are OLE compound binaries; the
// dominant colour cannot be read reliably, so the ARCHITECTURE §9 formula is
// used (hue = (N-1)*25, saturation 0.45, lightness 0.45).
AuraTheme _build(int n) {
  final hue = ((n - 1) * 25).toDouble();
  final primary = HSLColor.fromAHSL(1, hue, 0.45, 0.45).toColor();
  return AuraTheme(
    name: 'Aura-$n',
    primary: primary,
    gradientEnd: Color.lerp(primary, const Color(0xFF000000), 0.15)!,
    surface: HSLColor.fromAHSL(1, hue, 0.30, 0.95).toColor(),
    onSurface: HSLColor.fromAHSL(1, hue, 0.30, 0.15).toColor(),
  );
}

/// The 14 presets `Aura-1` .. `Aura-14`.
final List<AuraTheme> auraThemes = List<AuraTheme>.unmodifiable(
  List<AuraTheme>.generate(14, (int i) => _build(i + 1)),
);

const String defaultSkin = 'Aura-7';

/// Finds a preset by name; falls back to [defaultSkin].
AuraTheme auraByName(String? name) {
  for (final t in auraThemes) {
    if (t.name == name) return t;
  }
  return auraThemes[6];
}
