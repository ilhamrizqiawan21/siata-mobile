import 'package:flutter_test/flutter_test.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/features/tabungan/urut_generator.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await db.close();
  });

  test('nextUrut returns yyMM000001 on empty DB', () async {
    final urut = await nextUrut(db.transaksiDao, DateTime(2026, 12, 3));
    expect(urut, '2612000001');
  });

  test('nextUrut increments existing sequence in same month', () async {
    await db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: '2026-12-03',
        nomor: 1,
        kelas: 'I',
        urut: '2612000007',
        trx: '1',
        saldo: 10000,
      ),
    );

    final urut = await nextUrut(db.transaksiDao, DateTime(2026, 12, 3));
    expect(urut, '2612000008');
  });

  test('nextUrut resets to 000001 on a new month', () async {
    await db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: '2026-11-30',
        nomor: 1,
        kelas: 'I',
        urut: '2611000050',
        trx: '1',
        saldo: 10000,
      ),
    );

    final urut = await nextUrut(db.transaksiDao, DateTime(2026, 12, 1));
    expect(urut, '2612000001');
  });
}
