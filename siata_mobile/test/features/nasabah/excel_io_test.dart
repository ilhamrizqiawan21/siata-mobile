import 'dart:io';

import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/nasabah/excel_io.dart';

void main() {
  test('importNasabah: 3 rows with 1 duplicate adds 2 new nasabah', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: const Value<int>(1),
        nama: 'Existing',
        kelas: const Value<String>('I'),
        saldo: const Value<int>(50000),
      ),
    );

    final excel = Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet()!];
    sheet.appendRow(<CellValue>[
      TextCellValue('NOMOR'),
      TextCellValue('NAMA'),
      TextCellValue('KELAS'),
      TextCellValue('ALAMAT'),
      TextCellValue('SALDO'),
    ]);
    sheet.appendRow(<CellValue>[
      IntCellValue(1),
      TextCellValue('Duplicate'),
      TextCellValue('I'),
      TextCellValue('Alamat 1'),
      IntCellValue(99999),
    ]);
    sheet.appendRow(<CellValue>[
      IntCellValue(2),
      TextCellValue('Budi'),
      TextCellValue('II'),
      TextCellValue('Alamat 2'),
      IntCellValue(100000),
    ]);
    sheet.appendRow(<CellValue>[
      IntCellValue(3),
      TextCellValue('Siti'),
      TextCellValue('III'),
      TextCellValue('Alamat 3'),
      IntCellValue(250000),
    ]);
    final bytes = Uint8List.fromList(excel.encode()!);

    final svc = ExcelService(db);
    final res = await svc.importNasabahBytes(bytes);
    expect(res, isA<Ok<ImportNasabahResult>>());
    final ok = (res as Ok<ImportNasabahResult>).value;
    expect(ok.imported, 2);
    expect(ok.skipped, 1);

    final all = await db.nasabahDao.getAll();
    expect(all.length, 3);
    expect((await db.nasabahDao.byId(1))?.saldo, 50000);
    expect((await db.nasabahDao.byId(2))?.saldo, 100000);
    expect((await db.nasabahDao.byId(3))?.saldo, 250000);
  });

  test(
    'importNasabah: non-xlsx file returns Err(Import, File GAGAL)',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);

      final svc = ExcelService(db);
      final res = await svc.importNasabah(File('nasabah.xls'));
      expect(res, isA<Err<ImportNasabahResult>>());
      final err = res as Err<ImportNasabahResult>;
      expect(err.judul, 'Import');
      expect(err.pesan, 'File GAGAL');
    },
  );

  test(
    'exportNasabah, exportBank, exportPeminjam produce exact column headers',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);

      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(10),
          nama: 'Adi',
          kelas: const Value<String>('IV'),
          alamat: const Value<String>('Bandung'),
          saldo: const Value<int>(75000),
        ),
      );
      await db.bankDao.insertRow(
        BankTableCompanion.insert(
          no: const Value<int>(1),
          tanggal: '2026-12-06',
          kode: 'SETORAN',
          setor: const Value<int>(100000),
          ambil: const Value<int>(0),
          saldo: 100000,
        ),
      );
      await db.peminjamDao.insertRow(
        PeminjamTableCompanion.insert(
          nomor: const Value<int>(1),
          nama: 'Pak Joko',
          jabatan: const Value<String>('Guru'),
          alamat: const Value<String>('Jl. A'),
          nohp: const Value<String>('0812'),
          total: const Value<int>(500000),
          bayar: const Value<int>(200000),
          sisa: const Value<int>(300000),
        ),
      );

      final svc = ExcelService(db);

      final nWorkbook = Excel.decodeBytes(await svc.exportNasabahBytes());
      expect(nWorkbook.tables.containsKey('Rekap Saldo'), isTrue);
      final nHeader = nWorkbook.tables['Rekap Saldo']!.rows.first
          .map((Data? c) => c?.value.toString())
          .toList();
      expect(nHeader, <String>['NOMOR', 'NAMA', 'KELAS', 'ALAMAT', 'SALDO']);

      final bWorkbook = Excel.decodeBytes(await svc.exportBankBytes());
      final bHeader = bWorkbook.tables.values.first.rows.first
          .map((Data? c) => c?.value.toString())
          .toList();
      expect(bHeader, <String>[
        'NO',
        'TANGGAL',
        'KODE',
        'SETOR',
        'AMBIL',
        'SALDO',
      ]);

      final pWorkbook = Excel.decodeBytes(await svc.exportPeminjamBytes());
      final pHeader = pWorkbook.tables.values.first.rows.first
          .map((Data? c) => c?.value.toString())
          .toList();
      expect(pHeader, <String>[
        'NOMOR',
        'NAMA',
        'JABATAN',
        'ALAMAT',
        'NOHP',
        'TOTAL',
        'BAYAR',
        'SISA',
      ]);
    },
  );
}
