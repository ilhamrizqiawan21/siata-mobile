import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/tables.dart';
import '../../core/result.dart';

class NasabahService {
  NasabahService(this._db);

  final AppDatabase _db;

  Future<int> nextNomor() async {
    final rows = await _db.nasabahDao.getAll();
    if (rows.isEmpty) return 1;
    var maxNo = 0;
    for (final r in rows) {
      if (r.nomor > maxNo) maxNo = r.nomor;
    }
    return maxNo + 1;
  }

  Future<Result<void>> tambah({
    required int nomor,
    required String nama,
    required String kelas,
    required String alamat,
  }) async {
    final existing = await _db.nasabahDao.byId(nomor);
    if (existing != null) {
      return Err<void>(
        'NOMOR SALAH',
        'MAAF, Nomor Nasabah $nomor Sudah digunakan!\nSilahkan gunakan nomor lain!',
      );
    }
    await _db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: Value<int>(nomor),
        nama: nama.trim(),
        kelas: Value<String>(kelas),
        alamat: Value<String>(alamat.trim()),
        saldo: const Value<int>(0),
      ),
    );
    return const Ok<void>(null);
  }

  Future<Result<void>> edit({
    required int oldNomor,
    required int newNomor,
    required String nama,
    required String kelas,
    required String alamat,
    required int saldo,
  }) async {
    if (newNomor != oldNomor) {
      final existing = await _db.nasabahDao.byId(newNomor);
      if (existing != null) {
        return Err<void>(
          'NOMOR SALAH',
          'MAAF, Nomor Nasabah $newNomor Sudah digunakan!\nSilahkan gunakan nomor lain!',
        );
      }
    }
    await _db.transaction(() async {
      if (newNomor == oldNomor) {
        await _db.nasabahDao.updateRow(
          NasabahRow(
            nomor: newNomor,
            nama: nama.trim(),
            kelas: kelas,
            alamat: alamat.trim(),
            saldo: saldo,
          ),
        );
      } else {
        await _db.nasabahDao.deleteById(oldNomor);
        await _db.nasabahDao.insertRow(
          NasabahTableCompanion.insert(
            nomor: Value<int>(newNomor),
            nama: nama.trim(),
            kelas: Value<String>(kelas),
            alamat: Value<String>(alamat.trim()),
            saldo: Value<int>(saldo),
          ),
        );
        // TODO(spec): transactions under oldNomor are left as-is, matching the
        // presumed original behavior; owner to confirm before F5.
      }
    });
    return const Ok<void>(null);
  }

  /// Finds the first customer with `NAMA >= query` (case-insensitive, sorted by NAMA).
  Future<Result<NasabahRow>> cariByNama(String query) async {
    final q = query.trim().toUpperCase();
    final rows = await _db.nasabahDao.getAll();
    rows.sort(
      (NasabahRow a, NasabahRow b) =>
          a.nama.toUpperCase().compareTo(b.nama.toUpperCase()),
    );
    for (final r in rows) {
      if (r.nama.toUpperCase().compareTo(q) >= 0) {
        return Ok<NasabahRow>(r);
      }
    }
    return Err<NasabahRow>('Pencarian', 'Maaf, data $query tidak ditemukan!');
  }

  /// Deletes all transactions for [nomor] and then the customer in 1 transaction (§7.6).
  Future<void> hapusBerantai(int nomor) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.transaksiTable,
      )..where((TransaksiTable t) => t.nomor.equals(nomor))).go();
      await _db.nasabahDao.deleteById(nomor);
    });
  }

  /// Recomputes every customer's SALDO from their latest TRANSAKSI (URUT desc) in 1 transaction (§7.5).
  Future<void> repairSaldo() async {
    await _db.transaction(() async {
      final nasabahList = await _db.nasabahDao.getAll();
      for (final n in nasabahList) {
        final lastTrx =
            await (_db.select(_db.transaksiTable)
                  ..where((TransaksiTable t) => t.nomor.equals(n.nomor))
                  ..orderBy(<OrderingTerm Function(TransaksiTable)>[
                    (TransaksiTable t) => OrderingTerm.desc(t.urut),
                  ])
                  ..limit(1))
                .getSingleOrNull();
        final correctSaldo = lastTrx?.saldo ?? 0;
        if (n.saldo != correctSaldo) {
          await _db.nasabahDao.updateRow(n.copyWith(saldo: correctSaldo));
        }
      }
    });
  }

  Future<void> tambahKelas(String namaKelas) async {
    final rows = await _db.kelasDao.getAll();
    var maxKode = 0;
    for (final r in rows) {
      if (r.kode > maxKode) maxKode = r.kode;
    }
    await _db.kelasDao.insertRow(
      KelasTableCompanion.insert(
        kode: Value<int>(maxKode + 1),
        kelas: namaKelas.trim(),
      ),
    );
  }

  Future<void> editKelas(int kode, String namaKelas) async {
    await _db.kelasDao.updateRow(KelasRow(kode: kode, kelas: namaKelas.trim()));
  }

  Future<void> hapusKelas(int kode) async {
    await _db.kelasDao.deleteById(kode);
  }
}

final Provider<NasabahService> nasabahServiceProvider =
    Provider<NasabahService>(
      (Ref ref) => NasabahService(ref.watch(databaseProvider)),
    );

final StreamProvider<List<NasabahRow>> nasabahListProvider =
    StreamProvider<List<NasabahRow>>(
      (Ref ref) => ref.watch(databaseProvider).nasabahDao.watchAll(),
    );

final StreamProvider<List<KelasRow>> kelasListProvider =
    StreamProvider<List<KelasRow>>(
      (Ref ref) => ref.watch(databaseProvider).kelasDao.watchAll(),
    );
