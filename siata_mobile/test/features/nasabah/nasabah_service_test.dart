import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/nasabah/nasabah_service.dart';

void main() {
  late AppDatabase db;
  late NasabahService service;

  setUp(() {
    db = AppDatabase.memory();
    service = NasabahService(db);
  });

  tearDown(() async => db.close());

  test('tambah & nextNomor & duplicate check', () async {
    expect(await service.nextNomor(), 1);
    final r1 = await service.tambah(
      nomor: 1,
      nama: 'Ani',
      kelas: 'I',
      alamat: 'Jl. A',
    );
    expect(r1, isA<Ok<void>>());
    expect(await service.nextNomor(), 2);

    final dup = await service.tambah(
      nomor: 1,
      nama: 'Budi',
      kelas: 'II',
      alamat: 'Jl. B',
    );
    expect(dup, isA<Err<void>>());
    final e = dup as Err<void>;
    expect(e.judul, 'NOMOR SALAH');
    expect(
      e.pesan,
      'MAAF, Nomor Nasabah 1 Sudah digunakan!\nSilahkan gunakan nomor lain!',
    );
  });

  test('edit same nomor and changed nomor', () async {
    await service.tambah(nomor: 1, nama: 'Ani', kelas: 'I', alamat: 'A');
    await service.edit(
      oldNomor: 1,
      newNomor: 1,
      nama: 'Ani Baru',
      kelas: 'II',
      alamat: 'B',
      saldo: 5000,
    );
    var row = await db.nasabahDao.byId(1);
    expect(row!.nama, 'Ani Baru');
    expect(row.kelas, 'II');

    await service.edit(
      oldNomor: 1,
      newNomor: 10,
      nama: 'Ani 10',
      kelas: 'III',
      alamat: 'C',
      saldo: 5000,
    );
    expect(await db.nasabahDao.byId(1), isNull);
    row = await db.nasabahDao.byId(10);
    expect(row!.nama, 'Ani 10');
  });

  test('cariByNama >= query and not found', () async {
    await service.tambah(nomor: 1, nama: 'Ani', kelas: 'I', alamat: '');
    await service.tambah(nomor: 2, nama: 'Cici', kelas: 'I', alamat: '');

    final ok = await service.cariByNama('B') as Ok<NasabahRow>;
    expect(ok.value.nama, 'Cici');

    final err = await service.cariByNama('Z') as Err<NasabahRow>;
    expect(err.judul, 'Pencarian');
    expect(err.pesan, 'Maaf, data Z tidak ditemukan!');
  });

  test('hapusBerantai removes transactions and customer', () async {
    await service.tambah(nomor: 1, nama: 'Ani', kelas: 'I', alamat: '');
    await db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: '2026-12-03',
        nomor: 1,
        kelas: 'I',
        urut: '2612000001',
        trx: '1',
        setor: const Value<int>(10000),
        saldo: 10000,
      ),
    );
    await service.hapusBerantai(1);
    expect(await db.nasabahDao.byId(1), isNull);
    expect(await db.transaksiDao.getAll(), isEmpty);
  });

  test('repairSaldo recomputes SALDO from latest URUT or 0', () async {
    await service.tambah(nomor: 1, nama: 'Ani', kelas: 'I', alamat: '');
    await service.tambah(nomor: 2, nama: 'Budi', kelas: 'I', alamat: '');
    await db.nasabahDao.updateRow(
      const NasabahRow(
        nomor: 2,
        nama: 'Budi',
        kelas: 'I',
        alamat: '',
        saldo: 99999,
      ),
    );
    await db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: '2026-12-03',
        nomor: 1,
        kelas: 'I',
        urut: '2612000001',
        trx: '1',
        setor: const Value<int>(10000),
        saldo: 10000,
      ),
    );
    await db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: '2026-12-03',
        nomor: 1,
        kelas: 'I',
        urut: '2612000002',
        trx: '2',
        ambil: const Value<int>(2500),
        saldo: 7500,
      ),
    );

    await service.repairSaldo();
    expect((await db.nasabahDao.byId(1))!.saldo, 7500);
    expect((await db.nasabahDao.byId(2))!.saldo, 0);
  });
}
