import 'package:drift/drift.dart';

@DataClassName('KelasRow')
class KelasTable extends Table {
  @override
  String get tableName => 'KELAS';

  IntColumn get kode => integer().named('KODE')();
  TextColumn get kelas => text().named('KELAS')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{kode};
}

@DataClassName('NasabahRow')
@TableIndex(name: 'ix_nasabah_nama', columns: <Symbol>{#nama})
class NasabahTable extends Table {
  @override
  String get tableName => 'NASABAH';

  IntColumn get nomor => integer().named('NOMOR')();
  TextColumn get nama => text().named('NAMA')();
  TextColumn get kelas =>
      text().named('KELAS').withDefault(const Constant(''))();
  TextColumn get alamat =>
      text().named('ALAMAT').withDefault(const Constant(''))();
  IntColumn get saldo =>
      integer().named('SALDO').withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{nomor};
}

@DataClassName('TransaksiRow')
@TableIndex(name: 'ix_trx_nomor', columns: <Symbol>{#nomor, #urut})
@TableIndex(name: 'ix_trx_tgl', columns: <Symbol>{#tanggal})
class TransaksiTable extends Table {
  @override
  String get tableName => 'TRANSAKSI';

  IntColumn get id => integer().named('ID').autoIncrement()();
  TextColumn get tanggal => text().named('TANGGAL')();
  IntColumn get nomor => integer().named('NOMOR')();
  TextColumn get kelas => text().named('KELAS')();
  TextColumn get urut => text().named('URUT').unique()();
  TextColumn get trx => text().named('TRX')();
  IntColumn get setor =>
      integer().named('SETOR').withDefault(const Constant(0))();
  IntColumn get ambil =>
      integer().named('AMBIL').withDefault(const Constant(0))();
  IntColumn get saldo => integer().named('SALDO')();
  TextColumn get teller =>
      text().named('TELLER').withDefault(const Constant(''))();
}

@DataClassName('BankRow')
class BankTable extends Table {
  @override
  String get tableName => 'BANK';

  IntColumn get no => integer().named('NO')();
  TextColumn get tanggal => text().named('TANGGAL')();
  TextColumn get kode => text().named('KODE')();
  IntColumn get setor =>
      integer().named('SETOR').withDefault(const Constant(0))();
  IntColumn get ambil =>
      integer().named('AMBIL').withDefault(const Constant(0))();
  IntColumn get saldo => integer().named('SALDO')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{no};
}

@DataClassName('PeminjamRow')
class PeminjamTable extends Table {
  @override
  String get tableName => 'PEMINJAM';

  IntColumn get nomor => integer().named('NOMOR')();
  TextColumn get nama => text().named('NAMA')();
  TextColumn get jabatan =>
      text().named('JABATAN').withDefault(const Constant(''))();
  TextColumn get alamat =>
      text().named('ALAMAT').withDefault(const Constant(''))();
  TextColumn get nohp => text().named('NOHP').withDefault(const Constant(''))();
  IntColumn get total =>
      integer().named('TOTAL').withDefault(const Constant(0))();
  IntColumn get bayar =>
      integer().named('BAYAR').withDefault(const Constant(0))();
  IntColumn get sisa =>
      integer().named('SISA').withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{nomor};
}

@DataClassName('PinjamanRow')
class PinjamanTable extends Table {
  @override
  String get tableName => 'PINJAMAN';

  TextColumn get no => text().named('NO')();
  TextColumn get tanggal => text().named('TANGGAL')();
  IntColumn get kodePeminjam => integer().named('KODEPEMINJAM')();
  IntColumn get pinjaman => integer().named('PINJAMAN')();
  IntColumn get setoran =>
      integer().named('SETORAN').withDefault(const Constant(0))();
  IntColumn get sisa => integer().named('SISA')();
  TextColumn get keterangan =>
      text().named('KETERANGAN').withDefault(const Constant('BELUM LUNAS'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{no};
}

@DataClassName('PembayaranRow')
class PembayaranTable extends Table {
  @override
  String get tableName => 'PEMBAYARAN';

  TextColumn get no => text().named('NO')();
  TextColumn get tanggal => text().named('TANGGAL')();
  TextColumn get noTrans => text().named('NOTRANS')();
  IntColumn get kode => integer().named('KODE')();
  IntColumn get pinjaman => integer().named('PINJAMAN')();
  IntColumn get setoran => integer().named('SETORAN')();
  IntColumn get sisa => integer().named('SISA')();
  TextColumn get keterangan => text().named('KETERANGAN')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{no};
}

@DataClassName('SettingRow')
class SettingTable extends Table {
  @override
  String get tableName => 'SETTING';

  TextColumn get username => text().named('USERNAME')();
  TextColumn get passwordHash => text().named('PASSWORD_HASH')();
  TextColumn get passwordSalt => text().named('PASSWORD_SALT')();
  IntColumn get animasi =>
      integer().named('ANIMASI').withDefault(const Constant(3))();
  TextColumn get bground =>
      text().named('BGROUND').withDefault(const Constant(''))();
  TextColumn get alamat =>
      text().named('ALAMAT').withDefault(const Constant(''))();
  TextColumn get telpon =>
      text().named('TELPON').withDefault(const Constant(''))();
  TextColumn get instansi =>
      text().named('INSTANSI').withDefault(const Constant(''))();
  TextColumn get logo => text().named('LOGO').withDefault(const Constant(''))();
  IntColumn get adm => integer().named('ADM').withDefault(const Constant(5))();
  IntColumn get bgColor => integer().named('BGCOLOR').nullable()();
  IntColumn get graMode => integer().named('GRAMODE').nullable()();
  IntColumn get graColor => integer().named('GRACOLOR').nullable()();
  IntColumn get foreColor => integer().named('FORECOLOR').nullable()();
  IntColumn get formColor => integer().named('FORMCOLOR').nullable()();
  IntColumn get tabWarna1 => integer().named('TABWARNA1').nullable()();
  IntColumn get tabWarna2 => integer().named('TABWARNA2').nullable()();
  IntColumn get tabHuruf => integer().named('TABHURUF').nullable()();
  TextColumn get skin =>
      text().named('SKIN').withDefault(const Constant('Aura-7'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{username};
}
