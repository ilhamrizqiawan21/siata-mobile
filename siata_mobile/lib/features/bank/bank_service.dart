import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/result.dart';

/// Exact transaction codes stored in `BANK.KODE` (ARCHITECTURE §4.2, §7.7).
const List<String> bankKodeList = <String>[
  'SETORAN',
  'PENARIKAN',
  'BUNGA BANK',
  'ADM BANK',
  'KOREKSI',
];

class BankService {
  BankService(this._db);

  final AppDatabase _db;

  /// Persists a bank transaction and updates the running `BANK.SALDO`
  /// inside a single database transaction (ARCHITECTURE §7.7).
  Future<Result<int>> simpan({
    required String kode,
    required int jumlah,
    required DateTime tanggal,
  }) async {
    return _db.transaction<Result<int>>(() async {
      if (!bankKodeList.contains(kode)) {
        // TODO(spec): conservative guard for unexpected bank transaction code.
        return const Err<int>('ERROR', 'Kode transaksi bank tidak valid!');
      }
      if (jumlah == 0) {
        // TODO(spec): original FRMBANK has no empty-amount dialog; using §7.4 text.
        return const Err<int>('ERROR', 'Jumlah belum di isi!');
      }

      final last = await _db.bankDao.last();
      final saldoLama = last?.saldo ?? 0;
      final nextNo = (last?.no ?? 0) + 1;

      var setor = 0;
      var ambil = 0;

      switch (kode) {
        case 'SETORAN':
        case 'BUNGA BANK':
          if (jumlah < 0) {
            // TODO(spec): negative amounts are only permitted for KOREKSI.
            return const Err<int>('ERROR', 'Jumlah harus lebih dari 0!');
          }
          setor = jumlah;
        case 'PENARIKAN':
        case 'ADM BANK':
          if (jumlah < 0) {
            // TODO(spec): negative amounts are only permitted for KOREKSI.
            return const Err<int>('ERROR', 'Jumlah harus lebih dari 0!');
          }
          if (jumlah > saldoLama) {
            // TODO(spec): original FRMBANK has no insufficient-balance dialog; using §7.7 text.
            return const Err<int>('ERROR', 'Saldo bank tidak cukup!');
          }
          ambil = jumlah;
        case 'KOREKSI':
          setor = jumlah;
      }

      final saldoBaru = saldoLama + setor - ambil;
      await _db.bankDao.insertRow(
        BankTableCompanion.insert(
          no: Value<int>(nextNo),
          tanggal: toIsoDate(tanggal),
          kode: kode,
          setor: Value<int>(setor),
          ambil: Value<int>(ambil),
          saldo: saldoBaru,
        ),
      );
      return Ok<int>(saldoBaru);
    });
  }
}

final Provider<BankService> bankServiceProvider = Provider<BankService>(
  (Ref ref) => BankService(ref.watch(databaseProvider)),
);

final StreamProvider<List<BankRow>> bankListProvider =
    StreamProvider<List<BankRow>>(
      (Ref ref) => ref.watch(databaseProvider).bankDao.watchAll(),
    );
