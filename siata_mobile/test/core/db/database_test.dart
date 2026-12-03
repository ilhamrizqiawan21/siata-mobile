import 'package:flutter_test/flutter_test.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/db/password_hasher.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await db.close();
  });

  test('schema creates all 8 tables and sets PRAGMAs', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final tableNames = rows.map((r) => r.read<String>('name')).toSet();

    expect(
      tableNames,
      containsAll(<String>{
        'KELAS',
        'NASABAH',
        'TRANSAKSI',
        'BANK',
        'PEMINJAM',
        'PINJAMAN',
        'PEMBAYARAN',
        'SETTING',
      }),
    );
    expect(tableNames.length, 8);

    final userVersion = await db
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(userVersion.data.values.first, 1);

    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 0);
  });

  test('seed populates KELAS I..XII (KODE 1..12) and SETTING ADMIN', () async {
    final kelasList = await db.kelasDao.getAll();
    expect(kelasList.length, 12);
    expect(kelasList.map((k) => k.kode).toList(), <int>[
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
    ]);
    expect(kelasList.map((k) => k.kelas).toList(), <String>[
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
      'XII',
    ]);

    final admin = await db.settingDao.byId('ADMIN');
    expect(admin, isNotNull);
    expect(admin!.adm, 5);
    expect(admin.skin, 'Aura-7');
    expect(admin.instansi, 'SIATA');
    expect(admin.animasi, 3);
    expect(
      PasswordHasher.hash('admin', admin.passwordSalt),
      admin.passwordHash,
    );
  });

  test('PasswordHasher produces identical hash for admin and ADMIN', () {
    final salt = PasswordHasher.generateSalt();
    expect(
      PasswordHasher.hash('admin', salt),
      PasswordHasher.hash('ADMIN', salt),
    );
  });
}
