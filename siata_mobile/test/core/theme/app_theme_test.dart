import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/core/theme/aura_themes.dart';
import 'package:siata_mobile/core/theme/design_tokens.dart';

void main() {
  test('Garuda default + 14 Aura presets', () {
    expect(auraThemes.length, 14);
    expect(auraThemes.first.name, 'Aura-1');
    expect(auraThemes.last.name, 'Aura-14');
    expect(allSkinPresets.first.name, 'Garuda');
    expect(defaultSkin, 'Garuda');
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

  test(
    'buildAppTheme separates onSurface from onPrimary in light and dark',
    () {
      final light = buildAppTheme(null, brightness: Brightness.light);
      final lightColors = light.extension<SiataColors>()!;
      final lightTokens = light.extension<SiataTokens>()!;
      expect(lightColors.onPrimary, const Color(0xFFFFFFFF));
      expect(lightColors.onSurface, const Color(0xFF202938));
      expect(lightTokens.primary, const Color(0xFFB42336));
      expect(light.colorScheme.onSurface, const Color(0xFF202938));

      final dark = buildAppTheme(null, brightness: Brightness.dark);
      final darkColors = dark.extension<SiataColors>()!;
      final darkTokens = dark.extension<SiataTokens>()!;
      expect(darkColors.onPrimary, const Color(0xFFFFFFFF));
      expect(darkColors.onSurface, const Color(0xFFF3F4F6));
      expect(darkTokens.primary, const Color(0xFFDC3B52));
      expect(dark.colorScheme.onSurface, const Color(0xFFF3F4F6));
    },
  );

  test('custom legacy SETTING colours are preserved without overwrite', () {
    const customRow = SettingRow(
      username: 'ADMIN',
      passwordHash: 'h',
      passwordSalt: 's',
      animasi: 3,
      bground: '',
      alamat: '',
      telpon: '',
      instansi: 'SIATA',
      logo: '',
      adm: 5,
      bgColor: 0xFF0066CC,
      graMode: 0,
      graColor: 0xFF000080,
      foreColor: 0xFFFFFFFF,
      formColor: 0xFF101820,
      tabWarna1: 0xFF222222,
      tabWarna2: 0xFF333333,
      tabHuruf: 0xFFFFFFFF,
      skin: 'Garuda',
    );
    expect(hasCustomLegacyColors(customRow), isTrue);
    final theme = buildAppTheme(customRow, brightness: Brightness.light);
    final colors = theme.extension<SiataColors>()!;
    expect(colors.bgColor, const Color(0xFF0066CC));
    expect(colors.graColor, const Color(0xFF000080));
    expect(colors.formColor, const Color(0xFF101820));
    expect(colors.tabHuruf, const Color(0xFFFFFFFF));
    expect(colors.onSurface, const Color(0xFFFFFFFF));
  });
}
