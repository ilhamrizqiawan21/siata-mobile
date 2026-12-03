import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/core/theme/aura_themes.dart';

void main() {
  test('14 Aura presets, default Aura-7', () {
    expect(auraThemes.length, 14);
    expect(auraThemes.first.name, 'Aura-1');
    expect(auraThemes.last.name, 'Aura-14');
    expect(auraByName('Aura-7').name, 'Aura-7');
    expect(auraByName('nope').name, defaultSkin);
  });

  test('gradient direction follows GRAMODE', () {
    SiataColors c(int m) => SiataColors.fallback.copyWith(graMode: m);
    expect(c(0).gradient().begin, Alignment.centerLeft);
    expect(c(1).gradient().begin, Alignment.centerRight);
    expect(c(2).gradient().begin, Alignment.topCenter);
    expect(c(3).gradient().begin, Alignment.bottomCenter);
  });

  test('buildAppTheme installs SiataColors', () {
    final t = buildAppTheme(null);
    expect(t.extension<SiataColors>(), isNotNull);
  });
}
