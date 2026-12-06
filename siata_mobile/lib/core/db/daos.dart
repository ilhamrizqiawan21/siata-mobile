import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'daos.g.dart';

@DriftAccessor(tables: <Type>[KelasTable])
class KelasDao extends DatabaseAccessor<AppDatabase> with _$KelasDaoMixin {
  KelasDao(super.db);

  Future<List<KelasRow>> getAll() =>
      (select(kelasTable)..orderBy(<OrderingTerm Function(KelasTable)>[
            (KelasTable t) => OrderingTerm.asc(t.kode),
          ]))
          .get();

  Stream<List<KelasRow>> watchAll() =>
      (select(kelasTable)..orderBy(<OrderingTerm Function(KelasTable)>[
            (KelasTable t) => OrderingTerm.asc(t.kode),
          ]))
          .watch();

  Future<KelasRow?> byId(int kode) => (select(
    kelasTable,
  )..where((KelasTable t) => t.kode.equals(kode))).getSingleOrNull();

  Future<int> insertRow(KelasTableCompanion entry) =>
      into(kelasTable).insert(entry);

  Future<bool> updateRow(KelasRow row) => update(kelasTable).replace(row);

  Future<int> deleteById(int kode) =>
      (delete(kelasTable)..where((KelasTable t) => t.kode.equals(kode))).go();
}

@DriftAccessor(tables: <Type>[NasabahTable])
class NasabahDao extends DatabaseAccessor<AppDatabase> with _$NasabahDaoMixin {
  NasabahDao(super.db);

  Future<List<NasabahRow>> getAll() =>
      (select(nasabahTable)..orderBy(<OrderingTerm Function(NasabahTable)>[
            (NasabahTable t) => OrderingTerm.asc(t.nomor),
          ]))
          .get();

  Stream<List<NasabahRow>> watchAll({
    String orderBy = 'NOMOR',
    bool desc = false,
  }) {
    final query = select(nasabahTable)
      ..orderBy(<OrderingTerm Function(NasabahTable)>[
        (NasabahTable t) {
          final mode = desc ? OrderingMode.desc : OrderingMode.asc;
          switch (orderBy.toUpperCase()) {
            case 'NAMA':
              return OrderingTerm(expression: t.nama, mode: mode);
            case 'KELAS':
              return OrderingTerm(expression: t.kelas, mode: mode);
            case 'ALAMAT':
              return OrderingTerm(expression: t.alamat, mode: mode);
            case 'SALDO':
              return OrderingTerm(expression: t.saldo, mode: mode);
            case 'NOMOR':
            default:
              return OrderingTerm(expression: t.nomor, mode: mode);
          }
        },
      ]);
    return query.watch();
  }

  Future<NasabahRow?> byId(int nomor) => (select(
    nasabahTable,
  )..where((NasabahTable t) => t.nomor.equals(nomor))).getSingleOrNull();

  Future<int> insertRow(NasabahTableCompanion entry) =>
      into(nasabahTable).insert(entry);

  Future<bool> updateRow(NasabahRow row) => update(nasabahTable).replace(row);

  Future<int> deleteById(int nomor) => (delete(
    nasabahTable,
  )..where((NasabahTable t) => t.nomor.equals(nomor))).go();
}

@DriftAccessor(tables: <Type>[TransaksiTable])
class TransaksiDao extends DatabaseAccessor<AppDatabase>
    with _$TransaksiDaoMixin {
  TransaksiDao(super.db);

  Future<List<TransaksiRow>> getAll() =>
      (select(transaksiTable)..orderBy(<OrderingTerm Function(TransaksiTable)>[
            (TransaksiTable t) => OrderingTerm.asc(t.urut),
          ]))
          .get();

  Stream<List<TransaksiRow>> watchAll() =>
      (select(transaksiTable)..orderBy(<OrderingTerm Function(TransaksiTable)>[
            (TransaksiTable t) => OrderingTerm.asc(t.urut),
          ]))
          .watch();

  Future<TransaksiRow?> byId(int id) => (select(
    transaksiTable,
  )..where((TransaksiTable t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertRow(TransaksiTableCompanion entry) =>
      into(transaksiTable).insert(entry);

  Future<bool> updateRow(TransaksiRow row) =>
      update(transaksiTable).replace(row);

  Future<int> deleteById(int id) => (delete(
    transaksiTable,
  )..where((TransaksiTable t) => t.id.equals(id))).go();

  Stream<List<TransaksiRow>> watchByNomor(int nomor) =>
      (select(transaksiTable)
            ..where((TransaksiTable t) => t.nomor.equals(nomor))
            ..orderBy(<OrderingTerm Function(TransaksiTable)>[
              (TransaksiTable t) => OrderingTerm.asc(t.urut),
            ]))
          .watch();

  Stream<List<TransaksiRow>> watchByTanggal(String isoTanggal) =>
      (select(transaksiTable)
            ..where((TransaksiTable t) => t.tanggal.equals(isoTanggal))
            ..orderBy(<OrderingTerm Function(TransaksiTable)>[
              (TransaksiTable t) => OrderingTerm.asc(t.urut),
            ]))
          .watch();

  Future<String?> lastUrutWithPrefix(String prefix) async {
    final row =
        await (select(transaksiTable)
              ..where((TransaksiTable t) => t.urut.like('$prefix%'))
              ..orderBy(<OrderingTerm Function(TransaksiTable)>[
                (TransaksiTable t) => OrderingTerm.desc(t.urut),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row?.urut;
  }
}

@DriftAccessor(tables: <Type>[BankTable])
class BankDao extends DatabaseAccessor<AppDatabase> with _$BankDaoMixin {
  BankDao(super.db);

  Future<List<BankRow>> getAll() =>
      (select(bankTable)..orderBy(<OrderingTerm Function(BankTable)>[
            (BankTable t) => OrderingTerm.asc(t.no),
          ]))
          .get();

  Stream<List<BankRow>> watchAll() =>
      (select(bankTable)..orderBy(<OrderingTerm Function(BankTable)>[
            (BankTable t) => OrderingTerm.asc(t.no),
          ]))
          .watch();

  Future<BankRow?> byId(int no) => (select(
    bankTable,
  )..where((BankTable t) => t.no.equals(no))).getSingleOrNull();

  Future<int> insertRow(BankTableCompanion entry) =>
      into(bankTable).insert(entry);

  Future<bool> updateRow(BankRow row) => update(bankTable).replace(row);

  Future<int> deleteById(int no) =>
      (delete(bankTable)..where((BankTable t) => t.no.equals(no))).go();

  Future<BankRow?> last() =>
      (select(bankTable)
            ..orderBy(<OrderingTerm Function(BankTable)>[
              (BankTable t) => OrderingTerm.desc(t.no),
            ])
            ..limit(1))
          .getSingleOrNull();
}

@DriftAccessor(tables: <Type>[PeminjamTable])
class PeminjamDao extends DatabaseAccessor<AppDatabase>
    with _$PeminjamDaoMixin {
  PeminjamDao(super.db);

  Future<List<PeminjamRow>> getAll() =>
      (select(peminjamTable)..orderBy(<OrderingTerm Function(PeminjamTable)>[
            (PeminjamTable t) => OrderingTerm.asc(t.nomor),
          ]))
          .get();

  Stream<List<PeminjamRow>> watchAll() =>
      (select(peminjamTable)..orderBy(<OrderingTerm Function(PeminjamTable)>[
            (PeminjamTable t) => OrderingTerm.asc(t.nomor),
          ]))
          .watch();

  Future<PeminjamRow?> byId(int nomor) => (select(
    peminjamTable,
  )..where((PeminjamTable t) => t.nomor.equals(nomor))).getSingleOrNull();

  Future<int> insertRow(PeminjamTableCompanion entry) =>
      into(peminjamTable).insert(entry);

  Future<bool> updateRow(PeminjamRow row) => update(peminjamTable).replace(row);

  Future<int> deleteById(int nomor) => (delete(
    peminjamTable,
  )..where((PeminjamTable t) => t.nomor.equals(nomor))).go();
}

@DriftAccessor(tables: <Type>[PinjamanTable])
class PinjamanDao extends DatabaseAccessor<AppDatabase>
    with _$PinjamanDaoMixin {
  PinjamanDao(super.db);

  Future<List<PinjamanRow>> getAll() =>
      (select(pinjamanTable)..orderBy(<OrderingTerm Function(PinjamanTable)>[
            (PinjamanTable t) => OrderingTerm.asc(t.no),
          ]))
          .get();

  Stream<List<PinjamanRow>> watchAll() =>
      (select(pinjamanTable)..orderBy(<OrderingTerm Function(PinjamanTable)>[
            (PinjamanTable t) => OrderingTerm.asc(t.no),
          ]))
          .watch();

  Future<PinjamanRow?> byId(String no) => (select(
    pinjamanTable,
  )..where((PinjamanTable t) => t.no.equals(no))).getSingleOrNull();

  Future<int> insertRow(PinjamanTableCompanion entry) =>
      into(pinjamanTable).insert(entry);

  Future<bool> updateRow(PinjamanRow row) => update(pinjamanTable).replace(row);

  Future<int> deleteById(String no) =>
      (delete(pinjamanTable)..where((PinjamanTable t) => t.no.equals(no))).go();

  /// Returns the maximum numeric suffix after `P-` in `PINJAMAN.NO`, or 0.
  Future<int> maxNo() async {
    final rows = await select(pinjamanTable).get();
    var maxVal = 0;
    for (final row in rows) {
      if (row.no.startsWith('P-')) {
        final numPart = int.tryParse(row.no.substring(2));
        if (numPart != null && numPart > maxVal) {
          maxVal = numPart;
        }
      }
    }
    return maxVal;
  }
}

@DriftAccessor(tables: <Type>[PembayaranTable])
class PembayaranDao extends DatabaseAccessor<AppDatabase>
    with _$PembayaranDaoMixin {
  PembayaranDao(super.db);

  Future<List<PembayaranRow>> getAll() =>
      (select(pembayaranTable)
            ..orderBy(<OrderingTerm Function(PembayaranTable)>[
              (PembayaranTable t) => OrderingTerm.asc(t.no),
            ]))
          .get();

  Stream<List<PembayaranRow>> watchAll() =>
      (select(pembayaranTable)
            ..orderBy(<OrderingTerm Function(PembayaranTable)>[
              (PembayaranTable t) => OrderingTerm.asc(t.no),
            ]))
          .watch();

  Future<PembayaranRow?> byId(String no) => (select(
    pembayaranTable,
  )..where((PembayaranTable t) => t.no.equals(no))).getSingleOrNull();

  Future<int> insertRow(PembayaranTableCompanion entry) =>
      into(pembayaranTable).insert(entry);

  Future<bool> updateRow(PembayaranRow row) =>
      update(pembayaranTable).replace(row);

  Future<int> deleteById(String no) => (delete(
    pembayaranTable,
  )..where((PembayaranTable t) => t.no.equals(no))).go();

  /// Returns the maximum numeric suffix after `B-` in `PEMBAYARAN.NO`, or 0.
  Future<int> maxNo() async {
    final rows = await select(pembayaranTable).get();
    var maxVal = 0;
    for (final row in rows) {
      if (row.no.startsWith('B-')) {
        final numPart = int.tryParse(row.no.substring(2));
        if (numPart != null && numPart > maxVal) {
          maxVal = numPart;
        }
      }
    }
    return maxVal;
  }
}

@DriftAccessor(tables: <Type>[SettingTable])
class SettingDao extends DatabaseAccessor<AppDatabase> with _$SettingDaoMixin {
  SettingDao(super.db);

  Future<List<SettingRow>> getAll() => select(settingTable).get();

  Stream<List<SettingRow>> watchAll() => select(settingTable).watch();

  Future<SettingRow?> byId(String username) => (select(
    settingTable,
  )..where((SettingTable t) => t.username.equals(username))).getSingleOrNull();

  Future<int> insertRow(SettingTableCompanion entry) =>
      into(settingTable).insert(entry);

  Future<bool> updateRow(SettingRow row) => update(settingTable).replace(row);

  Future<int> deleteById(String username) => (delete(
    settingTable,
  )..where((SettingTable t) => t.username.equals(username))).go();
}
