import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

  /// Base name passed to `driftDatabase(name: dbBaseName)`.
  ///
  /// Kept as `'siata.sqlite'` so existing installations keep working:
  /// `drift_flutter` 0.3.1 appends `'.sqlite'` to `name`
  /// (`p.join((await getApplicationDocumentsDirectory()).path, '$name.sqlite')`),
  /// so the actual file on disk is `<documents>/siata.sqlite.sqlite`.
  static const String dbBaseName = 'siata.sqlite';

  /// Single source of truth for the SQLite file path opened by [AppDatabase.open].
  static Future<File> databaseFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(docs.path, '$dbBaseName.sqlite'));
  }

  factory AppDatabase.open() {
    return AppDatabase._(driftDatabase(name: dbBaseName));
  }

  factory AppDatabase.memory() {
    return AppDatabase._(NativeDatabase.memory());
  }

  factory AppDatabase.file(File file) {
    return AppDatabase._(NativeDatabase(file));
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
