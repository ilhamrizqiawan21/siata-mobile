import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/backup/backup_service.dart';

void main() {
  test('backup+restore on a live DB with open streams: no hang, streams '
      'refresh, DB stays usable', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dir = await Directory.systemTemp.createTemp('siata_live_');
    final db = AppDatabase.file(File(p.join(dir.path, 'live.sqlite')));
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    await db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: const Value<int>(7),
        nama: 'RINA',
        saldo: const Value<int>(300000),
      ),
    );

    final seen = <int>[];
    final sub = db.nasabahDao.watchAll().listen((r) => seen.add(r.length));
    addTearDown(sub.cancel);

    final svc = BackupService(
      db,
      resolveTempDir: () async => dir,
      resolveDocsDir: () async => dir,
    );
    final zip = await svc.createBackupZip().timeout(
      const Duration(seconds: 10),
    );
    expect(zip, isA<Ok<File>>());

    // DB must still be usable after backup.
    await db.nasabahDao.deleteById(7);
    expect(await db.nasabahDao.getAll(), isEmpty);

    final res = await svc
        .applyRestoreZip((zip as Ok<File>).value)
        .timeout(const Duration(seconds: 10));
    expect(res, isA<Ok<void>>());

    final rows = await db.nasabahDao.getAll();
    expect(rows.single.nama, 'RINA');
    expect(rows.single.saldo, 300000);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(seen.last, 1, reason: 'stream must emit restored data');
  });
}
