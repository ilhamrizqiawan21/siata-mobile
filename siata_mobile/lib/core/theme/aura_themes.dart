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

/// New default SIATA Garuda palette (F11) paired with legacy Aura-1..14 skins.
const String defaultSkin = 'Garuda';

const AuraTheme garudaTheme = AuraTheme(
  name: defaultSkin,
  primary: Color(0xFFB42336),
  gradientEnd: Color(0xFF821423),
  surface: Color(0xFFF4F6F9),
  onSurface: Color(0xFF202938),
);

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

/// The 14 legacy presets `Aura-1` .. `Aura-14`.
final List<AuraTheme> auraThemes = List<AuraTheme>.unmodifiable(
  List<AuraTheme>.generate(14, (int i) => _build(i + 1)),
);

/// All selectable skin presets, starting with the default `Garuda` theme.
final List<AuraTheme> allSkinPresets = List<AuraTheme>.unmodifiable(<AuraTheme>[
  garudaTheme,
  ...auraThemes,
]);

/// Finds a preset by name (`Garuda` or `Aura-1..14`); falls back to [defaultSkin].
AuraTheme auraByName(String? name) {
  if (name == null || name == garudaTheme.name) {
    return garudaTheme;
  }
  for (final t in auraThemes) {
    if (t.name == name) return t;
  }
  return garudaTheme;
}
