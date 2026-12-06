import 'dart:io';

import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';

final Provider<ExcelService> excelServiceProvider = Provider<ExcelService>((
  Ref ref,
) {
  return ExcelService(ref.watch(databaseProvider));
});

class ImportNasabahResult {
  const ImportNasabahResult({required this.imported, required this.skipped});

  final int imported;
  final int skipped;
}

/// Excel (.xlsx) import and export service (ARCHITECTURE §7.15).
class ExcelService {
  ExcelService(this._db);

  final AppDatabase _db;

  static const List<String> nasabahHeaders = <String>[
    'NOMOR',
    'NAMA',
    'KELAS',
    'ALAMAT',
    'SALDO',
  ];
  static const List<String> bankHeaders = <String>[
    'NO',
    'TANGGAL',
    'KODE',
    'SETOR',
    'AMBIL',
    'SALDO',
  ];
  static const List<String> peminjamHeaders = <String>[
    'NOMOR',
    'NAMA',
    'JABATAN',
    'ALAMAT',
    'NOHP',
    'TOTAL',
    'BAYAR',
    'SISA',
  ];

  /// Imports customers from an `.xlsx` [file].
  ///
  /// Row 1 is treated as header (`NOMOR, NAMA, KELAS, ALAMAT, SALDO`).
  /// Existing `NOMOR` rows are skipped and counted inside a single transaction.
  Future<Result<ImportNasabahResult>> importNasabah(File file) async {
    if (!file.path.toLowerCase().endsWith('.xlsx')) {
      // TODO(spec): .xls binary format is not supported by the excel package;
      // only .xlsx is supported, returning the original Err('Import', 'File GAGAL').
      return const Err<ImportNasabahResult>('Import', 'File GAGAL');
    }

    try {
      final bytes = await file.readAsBytes();
      return await importNasabahBytes(bytes);
    } catch (_) {
      return const Err<ImportNasabahResult>('Import', 'File GAGAL');
    }
  }

  /// Imports customers from raw `.xlsx` [bytes].
  Future<Result<ImportNasabahResult>> importNasabahBytes(
    Uint8List bytes,
  ) async {
    try {
      final workbook = Excel.decodeBytes(bytes);
      if (workbook.tables.isEmpty) {
        return const Err<ImportNasabahResult>('Import', 'File GAGAL');
      }
      final sheet = workbook.tables.values.first;
      final rows = sheet.rows;
      if (rows.isEmpty) {
        return const Err<ImportNasabahResult>('Import', 'File GAGAL');
      }

      final existingRows = await _db.nasabahDao.getAll();
      final existingNomors = existingRows
          .map((NasabahRow r) => r.nomor)
          .toSet();

      var imported = 0;
      var skipped = 0;
      final toInsert = <NasabahTableCompanion>[];

      for (var i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty) continue;

        final nomor = _cellToInt(_cellAt(row, 0));
        final nama = _cellToString(_cellAt(row, 1)).trim();
        if (nomor == null || nama.isEmpty) continue;

        if (existingNomors.contains(nomor)) {
          skipped++;
          continue;
        }
        existingNomors.add(nomor);

        final kelas = _cellToString(_cellAt(row, 2)).trim();
        final alamat = _cellToString(_cellAt(row, 3)).trim();
        final saldo = _cellToInt(_cellAt(row, 4)) ?? 0;

        toInsert.add(
          NasabahTableCompanion.insert(
            nomor: Value<int>(nomor),
            nama: nama,
            kelas: Value<String>(kelas),
            alamat: Value<String>(alamat),
            saldo: Value<int>(saldo),
          ),
        );
        imported++;
      }

      if (toInsert.isNotEmpty) {
        await _db.transaction(() async {
          for (final entry in toInsert) {
            await _db.nasabahDao.insertRow(entry);
          }
        });
      }

      return Ok<ImportNasabahResult>(
        ImportNasabahResult(imported: imported, skipped: skipped),
      );
    } catch (_) {
      return const Err<ImportNasabahResult>('Import', 'File GAGAL');
    }
  }

  Future<Result<ImportNasabahResult>?> pickAndImportNasabah() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['xlsx', 'xls'],
    );
    if (picked.isEmpty) return null;
    final path = picked.single.path;
    if (path == null || path.isEmpty) {
      return const Err<ImportNasabahResult>('Import', 'File GAGAL');
    }
    return importNasabah(File(path));
  }

  /// Exports `NASABAH` rows into `.xlsx` bytes with sheet `'Rekap Saldo'`.
  Future<Uint8List> exportNasabahBytes() async {
    final rows = await _db.nasabahDao.getAll();
    return _buildWorkbook(
      sheetName: 'Rekap Saldo',
      headers: nasabahHeaders,
      dataRows: rows
          .map(
            (NasabahRow r) => <CellValue>[
              IntCellValue(r.nomor),
              TextCellValue(r.nama),
              TextCellValue(r.kelas),
              TextCellValue(r.alamat),
              IntCellValue(r.saldo),
            ],
          )
          .toList(),
    );
  }

  /// Exports `BANK` rows into `.xlsx` bytes.
  Future<Uint8List> exportBankBytes() async {
    final rows = await _db.bankDao.getAll();
    return _buildWorkbook(
      sheetName: 'BANK',
      headers: bankHeaders,
      dataRows: rows
          .map(
            (BankRow r) => <CellValue>[
              IntCellValue(r.no),
              TextCellValue(r.tanggal),
              TextCellValue(r.kode),
              IntCellValue(r.setor),
              IntCellValue(r.ambil),
              IntCellValue(r.saldo),
            ],
          )
          .toList(),
    );
  }

  /// Exports `PEMINJAM` rows into `.xlsx` bytes.
  Future<Uint8List> exportPeminjamBytes() async {
    final rows = await _db.peminjamDao.getAll();
    return _buildWorkbook(
      sheetName: 'PEMINJAM',
      headers: peminjamHeaders,
      dataRows: rows
          .map(
            (PeminjamRow r) => <CellValue>[
              IntCellValue(r.nomor),
              TextCellValue(r.nama),
              TextCellValue(r.jabatan),
              TextCellValue(r.alamat),
              TextCellValue(r.nohp),
              IntCellValue(r.total),
              IntCellValue(r.bayar),
              IntCellValue(r.sisa),
            ],
          )
          .toList(),
    );
  }

  Future<void> shareNasabahExcel() async {
    final bytes = await exportNasabahBytes();
    await _shareBytes(bytes, 'Rekap_Saldo.xlsx');
  }

  Future<void> shareBankExcel() async {
    final bytes = await exportBankBytes();
    await _shareBytes(bytes, 'Transaksi_Bank.xlsx');
  }

  Future<void> sharePeminjamExcel() async {
    final bytes = await exportPeminjamBytes();
    await _shareBytes(bytes, 'Data_Peminjam.xlsx');
  }

  Future<void> _shareBytes(Uint8List bytes, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(file.path)]),
    );
  }

  Uint8List _buildWorkbook({
    required String sheetName,
    required List<String> headers,
    required List<List<CellValue>> dataRows,
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];
    sheet.appendRow(headers.map(TextCellValue.new).toList());
    for (final row in dataRows) {
      sheet.appendRow(row);
    }
    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? <int>[]);
  }

  static Data? _cellAt(List<Data?> row, int index) {
    if (index < 0 || index >= row.length) return null;
    return row[index];
  }

  static String _cellToString(Data? cell) {
    final value = cell?.value;
    if (value == null) return '';
    return switch (value) {
      TextCellValue(:final value) => value.text ?? '',
      IntCellValue(:final value) => '$value',
      DoubleCellValue(:final value) => '$value',
      BoolCellValue(:final value) => '$value',
      _ => value.toString(),
    };
  }

  static int? _cellToInt(Data? cell) {
    final value = cell?.value;
    if (value == null) return null;
    return switch (value) {
      IntCellValue(:final value) => value,
      DoubleCellValue(:final value) => value.round(),
      TextCellValue(:final value) => _parseNumToInt(value.text ?? ''),
      _ => _parseNumToInt(value.toString()),
    };
  }

  static int? _parseNumToInt(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned) ?? double.tryParse(cleaned)?.round();
  }
}
