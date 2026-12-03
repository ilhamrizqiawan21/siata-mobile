import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siata_mobile/core/prefs/print_settings.dart';

void main() {
  test('PrintSettings defaults match ARCHITECTURE §5', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final settings = await PrintSettings.load();

    expect(settings.font, 'Courier New');
    expect(settings.size, 8);
    expect(settings.m0, 6);
    expect(settings.m1, 0);
    expect(settings.m2, 70);
    expect(settings.k1, 0);
    expect(settings.k2, 6);
    expect(settings.k3, 18);
    expect(settings.k4, 22);
    expect(settings.k5, 37);
    expect(settings.k6, 52);
    expect(settings.k7, 70);
    expect(settings.i1, 0);
    expect(settings.i2, 0);
    expect(settings.tgl, 'dd/mm/yyyy');
    expect(settings.angka, '#,##0');
    expect(settings.strukAtas, 0);
    expect(settings.strukKiri, 0);
    expect(settings.menu, 0);
    expect(settings.sekolah, '');
  });

  test('PrintSettings save, load, and resetDefaults', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const modified = PrintSettings(size: 10, menu: 3, sekolah: 'SDN 1');
    await modified.save();

    final loaded = await PrintSettings.load();
    expect(loaded.size, 10);
    expect(loaded.menu, 3);
    expect(loaded.sekolah, 'SDN 1');

    final reset = await PrintSettings.resetDefaults();
    expect(reset.size, 8);
    expect(reset.menu, 0);
    expect(reset.sekolah, '');
  });
}
