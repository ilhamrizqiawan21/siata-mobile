import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/backup/backup_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'backup -> delete all data -> restore produces identical rows & saldo',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'siata_backup_test_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File(p.join(tempDir.path, 'siata.sqlite'));
      var db = AppDatabase.file(dbFile);
      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(1),
          nama: 'Budi',
          saldo: const Value<int>(100000),
        ),
      );
      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(2),
          nama: 'Ani',
          saldo: const Value<int>(250000),
        ),
      );

      final svc1 = BackupService(
        db,
        resolveDbFile: () async => dbFile,
        resolveTempDir: () async => tempDir,
        resolveDocsDir: () async => tempDir,
      );
      final backupRes = await svc1.createBackupZip(
        now: DateTime(2026, 12, 6, 10, 30, 0),
      );
      expect(backupRes, isA<Ok<File>>());
      final zipFile = (backupRes as Ok<File>).value;
      expect(p.basename(zipFile.path), 'SIATA_Backup_20261206_103000.zip');

      // Second handle on the same file; backup no longer closes the first.
      await db.close();
      db = AppDatabase.file(dbFile);
      addTearDown(db.close);
      for (final row in await db.nasabahDao.getAll()) {
        await db.nasabahDao.deleteById(row.nomor);
      }
      expect((await db.nasabahDao.getAll()).length, 0);

      final svc2 = BackupService(
        db,
        resolveDbFile: () async => dbFile,
        resolveTempDir: () async => tempDir,
        resolveDocsDir: () async => tempDir,
      );
      final restoreRes = await svc2.applyRestoreZip(zipFile);
      expect(restoreRes, isA<Ok<void>>());

      final restoredDb = AppDatabase.file(dbFile);
      addTearDown(restoredDb.close);
      final restoredRows = await restoredDb.nasabahDao.getAll();
      expect(restoredRows.length, 2);
      expect(restoredRows[0].saldo, 100000);
      expect(restoredRows[1].saldo, 250000);
    },
  );

  test(
    'zip without siata.sqlite is rejected and existing DB remains intact',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'siata_badzip_test_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File(p.join(tempDir.path, 'siata.sqlite'));
      final db = AppDatabase.file(dbFile);
      addTearDown(db.close);
      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(7),
          nama: 'Tetap Utuh',
          saldo: const Value<int>(300000),
        ),
      );

      final archive = Archive();
      final dummy = utf8.encode('not a db');
      archive.addFile(ArchiveFile('dummy.txt', dummy.length, dummy));
      final badZip = File(p.join(tempDir.path, 'bad.zip'));
      await badZip.writeAsBytes(ZipEncoder().encode(archive)!, flush: true);

      final svc = BackupService(
        db,
        resolveDbFile: () async => dbFile,
        resolveTempDir: () async => tempDir,
        resolveDocsDir: () async => tempDir,
      );
      final res = await svc.applyRestoreZip(badZip);
      expect(res, isA<Err<void>>());

      // Original DB is untouched
      final rows = await db.nasabahDao.getAll();
      expect(rows.length, 1);
      expect(rows.first.nama, 'Tetap Utuh');
      expect(rows.first.saldo, 300000);
    },
  );

  test(
    'AppDatabase.open() and default BackupService use same databaseFile() path',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final tempDir = await Directory.systemTemp.createTemp(
        'siata_default_path_',
      );
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            return tempDir.path;
          });
      addTearDown(() async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = await AppDatabase.databaseFile();
      expect(dbFile.path.endsWith('siata.sqlite.sqlite'), isTrue);

      final db = AppDatabase.open();
      addTearDown(db.close);
      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(55),
          nama: 'Path Test',
          saldo: const Value<int>(123000),
        ),
      );
      expect(await dbFile.exists(), isTrue);

      // BackupService without resolveDbFile must archive that exact file.
      final svc = BackupService(db);
      final zipRes = await svc.createBackupZip(
        now: DateTime(2026, 12, 6, 12, 0, 0),
      );
      expect(zipRes, isA<Ok<File>>());
      final zipFile = (zipRes as Ok<File>).value;

      // Verify siata.sqlite inside zip contains the inserted nasabah.
      final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
      final entry = archive.files.firstWhere(
        (ArchiveFile f) => f.name == BackupService.dbEntryName,
      );
      final inspectFile = File(p.join(tempDir.path, 'inspect.sqlite'));
      await inspectFile.writeAsBytes(entry.content as List<int>, flush: true);
      final inspectDb = AppDatabase.file(inspectFile);
      final inspected = await inspectDb.nasabahDao.byId(55);
      await inspectDb.close();
      expect(inspected?.nama, 'Path Test');
      expect(inspected?.saldo, 123000);

      // Delete all nasabah from default DB, then restore without resolveDbFile.
      await db.close();
      final db2 = AppDatabase.open();
      addTearDown(db2.close);
      for (final n in await db2.nasabahDao.getAll()) {
        await db2.nasabahDao.deleteById(n.nomor);
      }
      expect((await db2.nasabahDao.getAll()).length, 0);

      final svc2 = BackupService(db2);
      final restoreRes = await svc2.applyRestoreZip(zipFile);
      expect(restoreRes, isA<Ok<void>>());

      final db3 = AppDatabase.open();
      addTearDown(db3.close);
      final restored = await db3.nasabahDao.byId(55);
      expect(restored?.nama, 'Path Test');
      expect(restored?.saldo, 123000);
    },
  );
}
