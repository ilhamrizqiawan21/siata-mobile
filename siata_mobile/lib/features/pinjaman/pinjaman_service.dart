import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/tables.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';

class BayarOutcome {
  const BayarOutcome({
    required this.noBayar,
    required this.sisaBaru,
    required this.keterangan,
  });

  final String noBayar;
  final int sisaBaru;
  final String keterangan;
}

class PeminjamService {
  PeminjamService(this._db);

  final AppDatabase _db;

  Future<int> nextNomor() async {
    final rows = await _db.peminjamDao.getAll();
    var maxNo = 0;
    for (final r in rows) {
      if (r.nomor > maxNo) maxNo = r.nomor;
    }
    return maxNo + 1;
  }

  Future<Result<void>> tambah({
    required int? nomor,
    required String nama,
    required String jabatan,
    required String alamat,
    required String nohp,
  }) async {
    final cleanNama = nama.trim();
    if (cleanNama.isEmpty) {
      return const Err<void>('Error', 'Maaf Nama harus di isi!');
    }
    if (nomor == null || nomor <= 0) {
      return const Err<void>('SIATA', 'Maaf NOMOR harus di isi!');
    }
    return _db.transaction<Result<void>>(() async {
      final existing = await _db.peminjamDao.byId(nomor);
      if (existing != null) {
        return Err<void>(
          'NOMOR SALAH',
          'MAAF, Nomor $nomor Sudah digunakan!\nSilahkan gunakan nomor lain!',
        );
      }
      await _db.peminjamDao.insertRow(
        PeminjamTableCompanion.insert(
          nomor: Value<int>(nomor),
          nama: cleanNama,
          jabatan: Value<String>(jabatan.trim()),
          alamat: Value<String>(alamat.trim()),
          nohp: Value<String>(nohp.trim()),
          total: const Value<int>(0),
          bayar: const Value<int>(0),
          sisa: const Value<int>(0),
        ),
      );
      return const Ok<void>(null);
    });
  }

  Future<Result<void>> edit({
    required int oldNomor,
    required int? newNomor,
    required String nama,
    required String jabatan,
    required String alamat,
    required String nohp,
  }) async {
    final cleanNama = nama.trim();
    if (cleanNama.isEmpty) {
      return const Err<void>('Error', 'Maaf Nama harus di isi!');
    }
    if (newNomor == null || newNomor <= 0) {
      return const Err<void>('SIATA', 'Maaf NOMOR harus di isi!');
    }
    return _db.transaction<Result<void>>(() async {
      final current = await _db.peminjamDao.byId(oldNomor);
      if (current == null) {
        // TODO(spec): conservative guard if borrower record disappeared before save.
        return const Err<void>('ERROR', 'Data peminjam tidak ditemukan!');
      }
      if (newNomor != oldNomor) {
        final clash = await _db.peminjamDao.byId(newNomor);
        if (clash != null) {
          return Err<void>(
            'NOMOR SALAH',
            'MAAF, Nomor $newNomor Sudah digunakan!\nSilahkan gunakan nomor lain!',
          );
        }
        await _db.peminjamDao.deleteById(oldNomor);
        await _db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: Value<int>(newNomor),
            nama: cleanNama,
            jabatan: Value<String>(jabatan.trim()),
            alamat: Value<String>(alamat.trim()),
            nohp: Value<String>(nohp.trim()),
            total: Value<int>(current.total),
            bayar: Value<int>(current.bayar),
            sisa: Value<int>(current.sisa),
          ),
        );
        // TODO(spec): loans and payments under oldNomor are left as-is, matching
        // the presumed original behavior; same decision as NasabahService.edit.
      } else {
        await _db.peminjamDao.updateRow(
          current.copyWith(
            nama: cleanNama,
            jabatan: jabatan.trim(),
            alamat: alamat.trim(),
            nohp: nohp.trim(),
          ),
        );
      }
      return const Ok<void>(null);
    });
  }

  Result<void> _rejectIfSisa(PeminjamRow p) {
    if (p.sisa > 0) {
      return Err<void>(
        'GAGAL',
        'Maaf ${p.nama} ,tidak bisa dihapus. Sisa pinjaman yang harus dilunasi Rp ${fmtRp(p.sisa)}\n Data bisa dihapus jika Pinjaman telah dilunasi',
      );
    }
    return const Ok<void>(null);
  }

  Future<Result<void>> checkCanHapus(int nomor) async {
    final p = await _db.peminjamDao.byId(nomor);
    if (p == null) {
      // TODO(spec): guard when target borrower no longer exists.
      return const Err<void>('GAGAL', 'Data peminjam tidak ditemukan!');
    }
    return _rejectIfSisa(p);
  }

  /// Deletes all payments, loans, and the borrower record inside 1 DB transaction (§7.10).
  Future<Result<void>> hapus(int nomor) async {
    return _db.transaction<Result<void>>(() async {
      final p = await _db.peminjamDao.byId(nomor);
      if (p == null) {
        return const Ok<void>(null);
      }
      final check = _rejectIfSisa(p);
      if (check is Err<void>) {
        return check;
      }
      await (_db.delete(
        _db.pembayaranTable,
      )..where((PembayaranTable t) => t.kode.equals(nomor))).go();
      await (_db.delete(
        _db.pinjamanTable,
      )..where((PinjamanTable t) => t.kodePeminjam.equals(nomor))).go();
      await _db.peminjamDao.deleteById(nomor);
      return const Ok<void>(null);
    });
  }
}

class PinjamanService {
  PinjamanService(this._db);

  final AppDatabase _db;

  static String formatNo(String prefix, int number) =>
      '$prefix-${number.toString().padLeft(3, '0')}';

  Future<String> nextNoPinjam() async =>
      formatNo('P', await _db.pinjamanDao.maxNo() + 1);

  Future<String> nextNoBayar() async =>
      formatNo('B', await _db.pembayaranDao.maxNo() + 1);

  /// Records a new loan and updates the borrower's totals in 1 DB transaction (§7.11).
  Future<Result<String>> pinjam({
    required int? kodePeminjam,
    required int jumlah,
    required DateTime tanggal,
  }) async {
    return _db.transaction<Result<String>>(() async {
      if (kodePeminjam == null) {
        // TODO(spec): conservative guard when no borrower is selected.
        return const Err<String>('ERROR', 'Data peminjam tidak ditemukan!');
      }
      final peminjam = await _db.peminjamDao.byId(kodePeminjam);
      if (peminjam == null) {
        // TODO(spec): conservative guard when borrower code does not exist.
        return const Err<String>('ERROR', 'Data peminjam tidak ditemukan!');
      }
      if (jumlah <= 0) {
        // TODO(spec): original FRMPINJAMAN has no empty/zero loan check; using §7.4 text.
        return const Err<String>('ERROR', 'Jumlah belum di isi!');
      }

      final no = formatNo('P', await _db.pinjamanDao.maxNo() + 1);
      await _db.pinjamanDao.insertRow(
        PinjamanTableCompanion.insert(
          no: no,
          tanggal: toIsoDate(tanggal),
          kodePeminjam: kodePeminjam,
          pinjaman: jumlah,
          setoran: const Value<int>(0),
          sisa: jumlah,
          keterangan: const Value<String>('BELUM LUNAS'),
        ),
      );
      await _db.peminjamDao.updateRow(
        peminjam.copyWith(
          total: peminjam.total + jumlah,
          sisa: peminjam.sisa + jumlah,
        ),
      );
      return Ok<String>(no);
    });
  }

  /// Records a loan installment and updates PINJAMAN & PEMINJAM in 1 DB transaction (§7.12).
  Future<Result<BayarOutcome>> bayar({
    required String noPinjam,
    required int bayar,
    required DateTime tanggal,
  }) async {
    return _db.transaction<Result<BayarOutcome>>(() async {
      final pinjaman = await _db.pinjamanDao.byId(noPinjam);
      if (pinjaman == null) {
        // TODO(spec): guard when no loan is selected or missing.
        return const Err<BayarOutcome>(
          'ERROR',
          'Data pinjaman tidak ditemukan!',
        );
      }
      if (pinjaman.sisa <= 0 || pinjaman.keterangan == 'LUNAS') {
        // TODO(spec): guard preventing payment against an already-paid loan.
        return const Err<BayarOutcome>('ERROR', 'Pinjaman sudah lunas!');
      }
      if (bayar <= 0) {
        // TODO(spec): original FRMBAYAR has no empty/zero payment dialog; using §7.4 text.
        return const Err<BayarOutcome>('ERROR', 'Jumlah belum di isi!');
      }
      if (bayar > pinjaman.sisa) {
        return const Err<BayarOutcome>(
          'ERROR',
          'Jumlah Bayar tidak boleh lebih besar dari Sisa Pinjaman',
        );
      }
      final peminjam = await _db.peminjamDao.byId(pinjaman.kodePeminjam);
      if (peminjam == null) {
        // TODO(spec): conservative guard if borrower record is missing.
        return const Err<BayarOutcome>(
          'ERROR',
          'Data peminjam tidak ditemukan!',
        );
      }

      final noBayar = formatNo('B', await _db.pembayaranDao.maxNo() + 1);
      final sisaBaru = pinjaman.sisa - bayar;
      final ket = sisaBaru == 0 ? 'LUNAS' : 'BELUM LUNAS';

      await _db.pembayaranDao.insertRow(
        PembayaranTableCompanion.insert(
          no: noBayar,
          tanggal: toIsoDate(tanggal),
          noTrans: noPinjam,
          kode: pinjaman.kodePeminjam,
          pinjaman: pinjaman.pinjaman,
          setoran: bayar,
          sisa: sisaBaru,
          keterangan: ket,
        ),
      );
      await _db.pinjamanDao.updateRow(
        pinjaman.copyWith(
          setoran: pinjaman.setoran + bayar,
          sisa: sisaBaru,
          keterangan: ket,
        ),
      );
      await _db.peminjamDao.updateRow(
        peminjam.copyWith(
          bayar: peminjam.bayar + bayar,
          sisa: peminjam.sisa - bayar,
        ),
      );
      return Ok<BayarOutcome>(
        BayarOutcome(noBayar: noBayar, sisaBaru: sisaBaru, keterangan: ket),
      );
    });
  }
}

final Provider<PeminjamService> peminjamServiceProvider =
    Provider<PeminjamService>(
      (Ref ref) => PeminjamService(ref.watch(databaseProvider)),
    );

final Provider<PinjamanService> pinjamanServiceProvider =
    Provider<PinjamanService>(
      (Ref ref) => PinjamanService(ref.watch(databaseProvider)),
    );

final StreamProvider<List<PeminjamRow>> peminjamListProvider =
    StreamProvider<List<PeminjamRow>>(
      (Ref ref) => ref.watch(databaseProvider).peminjamDao.watchAll(),
    );

final StreamProvider<List<PinjamanRow>> pinjamanListProvider =
    StreamProvider<List<PinjamanRow>>(
      (Ref ref) => ref.watch(databaseProvider).pinjamanDao.watchAll(),
    );

final StreamProvider<List<PembayaranRow>> pembayaranListProvider =
    StreamProvider<List<PembayaranRow>>(
      (Ref ref) => ref.watch(databaseProvider).pembayaranDao.watchAll(),
    );
