import 'package:shared_preferences/shared_preferences.dart';

/// Print and UI preferences replacing `garuda.ini` (ARCHITECTURE §5).
class PrintSettings {
  const PrintSettings({
    this.font = defaultFont,
    this.size = defaultSize,
    this.m0 = defaultM0,
    this.m1 = defaultM1,
    this.m2 = defaultM2,
    this.k1 = defaultK1,
    this.k2 = defaultK2,
    this.k3 = defaultK3,
    this.k4 = defaultK4,
    this.k5 = defaultK5,
    this.k6 = defaultK6,
    this.k7 = defaultK7,
    this.i1 = defaultI1,
    this.i2 = defaultI2,
    this.tgl = defaultTgl,
    this.angka = defaultAngka,
    this.strukAtas = defaultStrukAtas,
    this.strukKiri = defaultStrukKiri,
    this.menu = defaultMenu,
    this.sekolah = defaultSekolah,
  });

  static const String defaultFont = 'Courier New';
  static const int defaultSize = 8;
  static const int defaultM0 = 6;
  static const int defaultM1 = 0;
  static const int defaultM2 = 70;
  static const int defaultK1 = 0;
  static const int defaultK2 = 6;
  static const int defaultK3 = 18;
  static const int defaultK4 = 22;
  static const int defaultK5 = 37;
  static const int defaultK6 = 52;
  static const int defaultK7 = 70;
  static const int defaultI1 = 0;
  static const int defaultI2 = 0;
  static const String defaultTgl = 'dd/mm/yyyy';
  static const String defaultAngka = '#,##0';
  static const int defaultStrukAtas = 0;
  static const int defaultStrukKiri = 0;
  static const int defaultMenu = 0;
  static const String defaultSekolah = '';

  static const String keyFont = 'FONT';
  static const String keySize = 'SIZE';
  static const String keyM0 = 'M0';
  static const String keyM1 = 'M1';
  static const String keyM2 = 'M2';
  static const String keyK1 = 'K1';
  static const String keyK2 = 'K2';
  static const String keyK3 = 'K3';
  static const String keyK4 = 'K4';
  static const String keyK5 = 'K5';
  static const String keyK6 = 'K6';
  static const String keyK7 = 'K7';
  static const String keyI1 = 'I1';
  static const String keyI2 = 'I2';
  static const String keyTgl = 'TGL';
  static const String keyAngka = 'ANGKA';
  static const String keyStrukAtas = 'STRUKATAS';
  static const String keyStrukKiri = 'STRUKKIRI';
  static const String keyMenu = 'MENU';
  static const String keySekolah = 'SEKOLAH';

  final String font;
  final int size;
  final int m0;
  final int m1;
  final int m2;
  final int k1;
  final int k2;
  final int k3;
  final int k4;
  final int k5;
  final int k6;
  final int k7;
  final int i1;
  final int i2;
  final String tgl;
  final String angka;
  final int strukAtas;
  final int strukKiri;
  final int menu;
  final String sekolah;

  static Future<PrintSettings> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return PrintSettings(
      font: p.getString(keyFont) ?? defaultFont,
      size: p.getInt(keySize) ?? defaultSize,
      m0: p.getInt(keyM0) ?? defaultM0,
      m1: p.getInt(keyM1) ?? defaultM1,
      m2: p.getInt(keyM2) ?? defaultM2,
      k1: p.getInt(keyK1) ?? defaultK1,
      k2: p.getInt(keyK2) ?? defaultK2,
      k3: p.getInt(keyK3) ?? defaultK3,
      k4: p.getInt(keyK4) ?? defaultK4,
      k5: p.getInt(keyK5) ?? defaultK5,
      k6: p.getInt(keyK6) ?? defaultK6,
      k7: p.getInt(keyK7) ?? defaultK7,
      i1: p.getInt(keyI1) ?? defaultI1,
      i2: p.getInt(keyI2) ?? defaultI2,
      tgl: p.getString(keyTgl) ?? defaultTgl,
      angka: p.getString(keyAngka) ?? defaultAngka,
      strukAtas: p.getInt(keyStrukAtas) ?? defaultStrukAtas,
      strukKiri: p.getInt(keyStrukKiri) ?? defaultStrukKiri,
      menu: p.getInt(keyMenu) ?? defaultMenu,
      sekolah: p.getString(keySekolah) ?? defaultSekolah,
    );
  }

  Future<void> save([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await Future.wait(<Future<bool>>[
      p.setString(keyFont, font),
      p.setInt(keySize, size),
      p.setInt(keyM0, m0),
      p.setInt(keyM1, m1),
      p.setInt(keyM2, m2),
      p.setInt(keyK1, k1),
      p.setInt(keyK2, k2),
      p.setInt(keyK3, k3),
      p.setInt(keyK4, k4),
      p.setInt(keyK5, k5),
      p.setInt(keyK6, k6),
      p.setInt(keyK7, k7),
      p.setInt(keyI1, i1),
      p.setInt(keyI2, i2),
      p.setString(keyTgl, tgl),
      p.setString(keyAngka, angka),
      p.setInt(keyStrukAtas, strukAtas),
      p.setInt(keyStrukKiri, strukKiri),
      p.setInt(keyMenu, menu),
      p.setString(keySekolah, sekolah),
    ]);
  }

  static Future<PrintSettings> resetDefaults([SharedPreferences? prefs]) async {
    const defaults = PrintSettings();
    await defaults.save(prefs);
    return defaults;
  }

  PrintSettings copyWith({
    String? font,
    int? size,
    int? m0,
    int? m1,
    int? m2,
    int? k1,
    int? k2,
    int? k3,
    int? k4,
    int? k5,
    int? k6,
    int? k7,
    int? i1,
    int? i2,
    String? tgl,
    String? angka,
    int? strukAtas,
    int? strukKiri,
    int? menu,
    String? sekolah,
  }) {
    return PrintSettings(
      font: font ?? this.font,
      size: size ?? this.size,
      m0: m0 ?? this.m0,
      m1: m1 ?? this.m1,
      m2: m2 ?? this.m2,
      k1: k1 ?? this.k1,
      k2: k2 ?? this.k2,
      k3: k3 ?? this.k3,
      k4: k4 ?? this.k4,
      k5: k5 ?? this.k5,
      k6: k6 ?? this.k6,
      k7: k7 ?? this.k7,
      i1: i1 ?? this.i1,
      i2: i2 ?? this.i2,
      tgl: tgl ?? this.tgl,
      angka: angka ?? this.angka,
      strukAtas: strukAtas ?? this.strukAtas,
      strukKiri: strukKiri ?? this.strukKiri,
      menu: menu ?? this.menu,
      sekolah: sekolah ?? this.sekolah,
    );
  }
}
