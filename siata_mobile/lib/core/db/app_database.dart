import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daos.dart';
import 'seed.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    KelasTable,
    NasabahTable,
    TransaksiTable,
    BankTable,
    PeminjamTable,
    PinjamanTable,
    PembayaranTable,
    SettingTable,
  ],
  daos: <Type>[
    KelasDao,
    NasabahDao,
    TransaksiDao,
    BankDao,
    PeminjamDao,
    PinjamanDao,
    PembayaranDao,
    SettingDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._(super.executor);

  factory AppDatabase.open() {
    return AppDatabase._(driftDatabase(name: 'siata.sqlite'));
  }

  factory AppDatabase.memory() {
    return AppDatabase._(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await seedDatabase(this);
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = OFF');
    },
  );
}

final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((Ref ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});
