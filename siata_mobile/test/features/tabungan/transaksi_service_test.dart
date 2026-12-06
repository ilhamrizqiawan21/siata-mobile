import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/tabungan/transaksi_service.dart';

void _expectOk(Result<int> res, int expected) {
  expect(res, isA<Ok<int>>().having((Ok<int> r) => r.value, 'value', expected));
}

void _expectErr(Result<int> res, String judul, String pesan) {
  expect(
    res,
    isA<Err<int>>()
        .having((Err<int> r) => r.judul, 'judul', judul)
        .having((Err<int> r) => r.pesan, 'pesan', pesan),
  );
}

void main() {
  late AppDatabase db;
  late TransaksiService svc;

  setUp(() async {
    db = AppDatabase.memory();
    svc = TransaksiService(db);
    await db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: const Value<int>(1),
        nama: 'Budi',
        kelas: const Value<String>('I'),
        saldo: const Value<int>(0),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('setoran increases saldo and records TRX=1 with URUT', () async {
    final tgl = DateTime(2026, 12, 3);
    final res = await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.setoran,
      jumlah: 100000,
      teller: 'ANI',
    );
    _expectOk(res, 100000);

    final n = await db.nasabahDao.byId(1);
    expect(n?.saldo, 100000);

    final rows = await db.transaksiDao.getAll();
    expect(rows.length, 1);
    expect(rows.first.urut, '2612000001');
    expect(rows.first.trx, '1');
    expect(rows.first.setor, 100000);
    expect(rows.first.ambil, 0);
    expect(rows.first.saldo, 100000);
    expect(rows.first.teller, 'ANI');
  });

  test('URUT increments within month and resets on new month', () async {
    await svc.simpan(
      nomor: 1,
      tanggal: DateTime(2026, 12, 3),
      kode: KodeTrx.setoran,
      jumlah: 10000,
      teller: 'ANI',
    );
    await svc.simpan(
      nomor: 1,
      tanggal: DateTime(2026, 12, 5),
      kode: KodeTrx.setoran,
      jumlah: 20000,
      teller: 'ANI',
    );
    await svc.simpan(
      nomor: 1,
      tanggal: DateTime(2027, 1, 2),
      kode: KodeTrx.setoran,
      jumlah: 5000,
      teller: 'ANI',
    );

    final rows = await db.transaksiDao.getAll();
    expect(rows.map((TransaksiRow r) => r.urut).toList(), <String>[
      '2612000001',
      '2612000002',
      '2701000001',
    ]);
  });

  test('penarikan <= maks succeeds and updates saldo', () async {
    final tgl = DateTime(2026, 12, 3);
    await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.setoran,
      jumlah: 100000,
      teller: 'ANI',
    );

    // Default ADM is 5, so maks = 99.995.
    final res = await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.penarikan,
      jumlah: 99995,
      teller: 'ANI',
    );
    _expectOk(res, 5);
    expect((await db.nasabahDao.byId(1))?.saldo, 5);
  });

  test(
    'penarikan > maks (and != saldo) is rejected with exact message',
    () async {
      final tgl = DateTime(2026, 12, 3);
      await svc.simpan(
        nomor: 1,
        tanggal: tgl,
        kode: KodeTrx.setoran,
        jumlah: 100000,
        teller: 'ANI',
      );

      final res = await svc.simpan(
        nomor: 1,
        tanggal: tgl,
        kode: KodeTrx.penarikan,
        jumlah: 99996,
        teller: 'ANI',
      );
      _expectErr(
        res,
        'ERROR',
        'Pengambilan terlalu besar!\n Maksimal yang dapat di ambil Rp. 99.995',
      );
      expect((await db.nasabahDao.byId(1))?.saldo, 100000);
      expect((await db.transaksiDao.getAll()).length, 1);
    },
  );

  test(
    'tarik seluruhnya produces 2 rows (ADM + PENARIKAN) and saldo 0',
    () async {
      final tgl = DateTime(2026, 12, 3);
      await svc.simpan(
        nomor: 1,
        tanggal: tgl,
        kode: KodeTrx.setoran,
        jumlah: 100000,
        teller: 'ANI',
      );

      final res = await svc.simpan(
        nomor: 1,
        tanggal: tgl,
        kode: KodeTrx.penarikan,
        jumlah: 100000,
        teller: 'ANI',
      );
      _expectOk(res, 0);
      expect((await db.nasabahDao.byId(1))?.saldo, 0);

      final rows = await db.transaksiDao.getAll();
      expect(rows.length, 3);

      final admRow = rows[1];
      expect(admRow.trx, '4');
      expect(admRow.setor, 0);
      expect(admRow.ambil, 5);
      expect(admRow.saldo, 99995);
      expect(admRow.urut, '2612000002');

      final tarikRow = rows[2];
      expect(tarikRow.trx, '2');
      expect(tarikRow.setor, 0);
      expect(tarikRow.ambil, 99995);
      expect(tarikRow.saldo, 0);
      expect(tarikRow.urut, '2612000003');
    },
  );

  test('koreksi supports negative amount and rejects overdraft', () async {
    final tgl = DateTime(2026, 12, 3);
    await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.setoran,
      jumlah: 50000,
      teller: 'ANI',
    );

    final okRes = await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.koreksi,
      jumlah: -15000,
      teller: 'ANI',
    );
    _expectOk(okRes, 35000);
    expect((await db.nasabahDao.byId(1))?.saldo, 35000);

    final rows = await db.transaksiDao.getAll();
    expect(rows.last.trx, '3');
    expect(rows.last.setor, -15000);
    expect(rows.last.ambil, 0);
    expect(rows.last.saldo, 35000);

    final errRes = await svc.simpan(
      nomor: 1,
      tanggal: tgl,
      kode: KodeTrx.koreksi,
      jumlah: -40000,
      teller: 'ANI',
    );
    _expectErr(
      errRes,
      'ERROR',
      'Pengambilan terlalu besar!\n Maksimal yang dapat di ambil Rp. 35.000',
    );
    expect((await db.nasabahDao.byId(1))?.saldo, 35000);
  });

  test('rejects unknown nomor and zero jumlah', () async {
    final missing = await svc.simpan(
      nomor: 999,
      tanggal: DateTime(2026, 12, 3),
      kode: KodeTrx.setoran,
      jumlah: 5000,
      teller: 'ANI',
    );
    _expectErr(missing, 'Nomor Salah', 'Data tidak ditemukan!');

    final zero = await svc.simpan(
      nomor: 1,
      tanggal: DateTime(2026, 12, 3),
      kode: KodeTrx.setoran,
      jumlah: 0,
      teller: 'ANI',
    );
    _expectErr(zero, 'ERROR', 'Jumlah belum di isi!');
  });

  test('updateTampilan persists colors, graMode, and animasi', () async {
    await svc.updateTampilan(
      bgColor: 0xFF112233,
      graMode: 0,
      tabWarna1: 0xFFAABBCC,
      animasi: 1,
    );
    final settings = await db.settingDao.getAll();
    expect(settings.first.bgColor, 0xFF112233);
    expect(settings.first.graMode, 0);
    expect(settings.first.tabWarna1, 0xFFAABBCC);
    expect(settings.first.animasi, 1);
  });
}
