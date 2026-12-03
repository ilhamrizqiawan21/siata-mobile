import 'package:drift/drift.dart';

import 'app_database.dart';
import 'password_hasher.dart';

const List<String> _romanClasses = <String>[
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
];

/// Seeds initial `KELAS` (I..XII) and default `SETTING` (`ADMIN`) rows on DB creation.
Future<void> seedDatabase(AppDatabase db) async {
  await db.batch((Batch batch) {
    batch.insertAll(
      db.kelasTable,
      List<KelasTableCompanion>.generate(
        _romanClasses.length,
        (int index) => KelasTableCompanion.insert(
          kode: Value<int>(index + 1),
          kelas: _romanClasses[index],
        ),
      ),
    );

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash('ADMIN', salt);

    batch.insert(
      db.settingTable,
      SettingTableCompanion.insert(
        username: 'ADMIN',
        passwordHash: hash,
        passwordSalt: salt,
        animasi: const Value<int>(3),
        bground: const Value<String>(''),
        alamat: const Value<String>('Sistem Informasi Administrasi Tabungan'),
        telpon: const Value<String>(''),
        instansi: const Value<String>('SIATA'),
        logo: const Value<String>(''),
        adm: const Value<int>(5),
        bgColor: const Value<int?>(0xFF000000),
        graMode: const Value<int?>(3),
        graColor: const Value<int?>(0xFF8000FF),
        foreColor: const Value<int?>(0xFFFFFFFF),
        formColor: const Value<int?>(0xFF0F0F0F),
        tabWarna1: const Value<int?>(0xFFC0C0C0),
        tabWarna2: const Value<int?>(0xFF808080),
        tabHuruf: const Value<int?>(0xFF000000),
        skin: const Value<String>('Aura-7'),
      ),
    );
  });
}
