import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import 'urut_generator.dart';

/// Transaction code stored in `TRANSAKSI.TRX` (ARCHITECTURE §4.2).
enum KodeTrx {
  setoran('1', 'SETORAN'),
  penarikan('2', 'PENARIKAN'),
  koreksi('3', 'KOREKSI'),
  adm('4', 'BIAYA ADM'),
  tutupBuku('5', 'SALDO TUTUP BUKU');

  const KodeTrx(this.code, this.label);

  final String code;
  final String label;

  static KodeTrx? fromCode(String code) {
    for (final item in values) {
      if (item.code == code) return item;
    }
    return null;
  }
}

/// Daily transaction row enriched with the customer's `NAMA`.
class DailyTrxRow {
  const DailyTrxRow({required this.trx, required this.nama});

  final TransaksiRow trx;
  final String nama;
}

class TransaksiService {
  TransaksiService(this._db);

  final AppDatabase _db;

  /// Persists a savings transaction (`setoran`, `penarikan`, or `koreksi`)
  /// atomically inside a single database transaction (ARCHITECTURE §7.3–7.4).
  ///
  /// Returns `Ok(saldoBaru)` on success or `Err(judul, pesan)` on rejection.
  Future<Result<int>> simpan({
    required int nomor,
    required DateTime tanggal,
    required KodeTrx kode,
    required int jumlah,
    required String teller,
  }) async {
    return _db.transaction<Result<int>>(() async {
      final nasabah = await _db.nasabahDao.byId(nomor);
      if (nasabah == null) {
        return const Err<int>('Nomor Salah', 'Data tidak ditemukan!');
      }
      if (jumlah == 0) {
        // TODO(spec): original has no empty-amount text; using this per spec.
        return const Err<int>('ERROR', 'Jumlah belum di isi!');
      }

      final settings = await _db.settingDao.getAll();
      final adm = settings.isEmpty ? 5 : settings.first.adm;
      final isoTanggal = toIsoDate(tanggal);

      late final int saldoBaru;
      switch (kode) {
        case KodeTrx.setoran:
          if (jumlah < 0) {
            // TODO(spec): message not in original strings; guard kept conservative.
            return const Err<int>(
              'ERROR',
              'Jumlah setoran harus lebih dari 0!',
            );
          }
          saldoBaru = nasabah.saldo + jumlah;
          await _insertRow(
            tanggal: isoTanggal,
            nomor: nomor,
            kelas: nasabah.kelas,
            urut: await nextUrut(_db.transaksiDao, tanggal),
            trx: KodeTrx.setoran.code,
            setor: jumlah,
            ambil: 0,
            saldo: saldoBaru,
            teller: teller,
          );
        case KodeTrx.koreksi:
          saldoBaru = nasabah.saldo + jumlah;
          if (saldoBaru < 0) {
            return Err<int>(
              'ERROR',
              'Pengambilan terlalu besar!\n Maksimal yang dapat di ambil Rp. ${fmtRp(nasabah.saldo)}',
            );
          }
          await _insertRow(
            tanggal: isoTanggal,
            nomor: nomor,
            kelas: nasabah.kelas,
            urut: await nextUrut(_db.transaksiDao, tanggal),
            trx: KodeTrx.koreksi.code,
            setor: jumlah,
            ambil: 0,
            saldo: saldoBaru,
            teller: teller,
          );
        case KodeTrx.penarikan:
          if (jumlah < 0) {
            // TODO(spec): message not in original strings; guard kept conservative.
            return const Err<int>(
              'ERROR',
              'Jumlah penarikan harus lebih dari 0!',
            );
          }
          final maks = nasabah.saldo - adm;
          if (jumlah == nasabah.saldo) {
            if (nasabah.saldo < adm) {
              // TODO(spec): conservative guard when SALDO < ADM on full withdrawal.
              return const Err<int>(
                'ERROR',
                'Pengambilan terlalu besar!\n Maksimal yang dapat di ambil Rp. 0',
              );
            }
            final afterAdm = nasabah.saldo - adm;
            await _insertRow(
              tanggal: isoTanggal,
              nomor: nomor,
              kelas: nasabah.kelas,
              urut: await nextUrut(_db.transaksiDao, tanggal),
              trx: KodeTrx.adm.code,
              setor: 0,
              ambil: adm,
              saldo: afterAdm,
              teller: teller,
            );
            await _insertRow(
              tanggal: isoTanggal,
              nomor: nomor,
              kelas: nasabah.kelas,
              urut: await nextUrut(_db.transaksiDao, tanggal),
              trx: KodeTrx.penarikan.code,
              setor: 0,
              ambil: afterAdm,
              saldo: 0,
              teller: teller,
            );
            saldoBaru = 0;
          } else if (jumlah > maks) {
            final safeMaks = maks < 0 ? 0 : maks;
            return Err<int>(
              'ERROR',
              'Pengambilan terlalu besar!\n Maksimal yang dapat di ambil Rp. ${fmtRp(safeMaks)}',
            );
          } else {
            saldoBaru = nasabah.saldo - jumlah;
            await _insertRow(
              tanggal: isoTanggal,
              nomor: nomor,
              kelas: nasabah.kelas,
              urut: await nextUrut(_db.transaksiDao, tanggal),
              trx: KodeTrx.penarikan.code,
              setor: 0,
              ambil: jumlah,
              saldo: saldoBaru,
              teller: teller,
            );
          }
        case KodeTrx.adm:
        case KodeTrx.tutupBuku:
          // TODO(spec): unreachable from UI; message not in original strings.
          return const Err<int>('ERROR', 'Kode transaksi tidak valid!');
      }

      await _db.nasabahDao.updateRow(nasabah.copyWith(saldo: saldoBaru));
      return Ok<int>(saldoBaru);
    });
  }

  Future<void> _insertRow({
    required String tanggal,
    required int nomor,
    required String kelas,
    required String urut,
    required String trx,
    required int setor,
    required int ambil,
    required int saldo,
    required String teller,
  }) {
    return _db.transaksiDao.insertRow(
      TransaksiTableCompanion.insert(
        tanggal: tanggal,
        nomor: nomor,
        kelas: kelas,
        urut: urut,
        trx: trx,
        setor: Value<int>(setor),
        ambil: Value<int>(ambil),
        saldo: saldo,
        teller: Value<String>(teller),
      ),
    );
  }

  /// Persists display settings (`BGCOLOR`, `GRACOLOR`, `GRAMODE`, `FORECOLOR`,
  /// `FORMCOLOR`, `TABWARNA1`, `TABWARNA2`, `TABHURUF`, `ANIMASI`) to `SETTING`.
  Future<void> updateTampilan({
    int? bgColor,
    int? graColor,
    int? graMode,
    int? foreColor,
    int? formColor,
    int? tabWarna1,
    int? tabWarna2,
    int? tabHuruf,
    int? animasi,
  }) async {
    final rows = await _db.settingDao.getAll();
    if (rows.isEmpty) return;
    final current = rows.first;
    await _db.settingDao.updateRow(
      current.copyWith(
        bgColor: bgColor != null ? Value<int?>(bgColor) : const Value.absent(),
        graColor: graColor != null
            ? Value<int?>(graColor)
            : const Value.absent(),
        graMode: graMode != null ? Value<int?>(graMode) : const Value.absent(),
        foreColor: foreColor != null
            ? Value<int?>(foreColor)
            : const Value.absent(),
        formColor: formColor != null
            ? Value<int?>(formColor)
            : const Value.absent(),
        tabWarna1: tabWarna1 != null
            ? Value<int?>(tabWarna1)
            : const Value.absent(),
        tabWarna2: tabWarna2 != null
            ? Value<int?>(tabWarna2)
            : const Value.absent(),
        tabHuruf: tabHuruf != null
            ? Value<int?>(tabHuruf)
            : const Value.absent(),
        animasi: animasi ?? current.animasi,
      ),
    );
  }

  /// Restores legacy display colour overrides back to factory seed defaults
  /// so the active `SKIN` (`Garuda` / `Aura-1..14`) drives the full palette.
  Future<void> resetTampilan() async {
    final rows = await _db.settingDao.getAll();
    if (rows.isEmpty) return;
    final current = rows.first;
    await _db.settingDao.updateRow(
      current.copyWith(
        bgColor: const Value<int?>(LegacySettingDefaults.bgColor),
        graColor: const Value<int?>(LegacySettingDefaults.graColor),
        graMode: const Value<int?>(3),
        foreColor: const Value<int?>(LegacySettingDefaults.foreColor),
        formColor: const Value<int?>(LegacySettingDefaults.formColor),
        tabWarna1: const Value<int?>(LegacySettingDefaults.tabWarna1),
        tabWarna2: const Value<int?>(LegacySettingDefaults.tabWarna2),
        tabHuruf: const Value<int?>(LegacySettingDefaults.tabHuruf),
      ),
    );
  }
}

final Provider<TransaksiService> transaksiServiceProvider =
    Provider<TransaksiService>(
      (Ref ref) => TransaksiService(ref.watch(databaseProvider)),
    );

final StreamProvider<List<TransaksiRow>> transaksiAllProvider =
    StreamProvider<List<TransaksiRow>>(
      (Ref ref) => ref.watch(databaseProvider).transaksiDao.watchAll(),
    );

final transaksiByNomorProvider = StreamProvider.family<List<TransaksiRow>, int>(
  (Ref ref, int nomor) =>
      ref.watch(databaseProvider).transaksiDao.watchByNomor(nomor),
);

final transaksiByTanggalProvider =
    StreamProvider.family<List<TransaksiRow>, String>(
      (Ref ref, String isoTanggal) =>
          ref.watch(databaseProvider).transaksiDao.watchByTanggal(isoTanggal),
    );
