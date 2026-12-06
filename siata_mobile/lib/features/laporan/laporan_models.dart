import 'dart:typed_data';

import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/format/terbilang.dart';

const String reportKodeLegend =
    'KODE : 1 : Setoran        2 : Penarikan     3 : Koreksi        '
    '4 : Biaya Administrasi   5 : Saldo Tutup Buku';

class ReportHeaderData {
  const ReportHeaderData({
    required this.instansi,
    required this.alamat,
    required this.telpon,
    this.logoBytes,
  });

  final String instansi;
  final String alamat;
  final String telpon;
  final Uint8List? logoBytes;
}

class LapTransInputRow {
  const LapTransInputRow({
    required this.isoTanggal,
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.trx,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final String isoTanggal;
  final int nomor;
  final String nama;
  final String kelas;
  final String trx;
  final int setor;
  final int ambil;
  final int saldo;
}

class LapTransRow {
  const LapTransRow({
    required this.tanggal,
    required this.no,
    required this.nama,
    required this.kelas,
    required this.kode,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final String tanggal;
  final String no;
  final String nama;
  final String kelas;
  final String kode;
  final int setor;
  final int ambil;
  final int saldo;
}

class LapTransModel {
  const LapTransModel({
    required this.header,
    required this.judul,
    required this.periode,
    required this.kelasFilter,
    required this.rows,
    required this.totalSetor,
    required this.totalAmbil,
    required this.legend,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final String judul;
  final String periode;
  final String kelasFilter;
  final List<LapTransRow> rows;
  final int totalSetor;
  final int totalAmbil;
  final String legend;
  final DateTime printedAt;
  final String angkaPattern;
}

LapTransModel buildLaporanTransaksiModel({
  required ReportHeaderData header,
  required DateTime startDate,
  required DateTime endDate,
  required String kelasFilter,
  required List<LapTransInputRow> inputRows,
  required String tglPattern,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  var totalSetor = 0;
  var totalAmbil = 0;
  final rows = <LapTransRow>[];
  for (final r in inputRows) {
    final dt = _safeParseDate(r.isoTanggal);
    final formattedDate = dt == null ? r.isoTanggal : fmtTgl(dt, tglPattern);
    totalSetor += r.setor;
    totalAmbil += r.ambil;
    rows.add(
      LapTransRow(
        tanggal: formattedDate,
        no: r.nomor.toString(),
        nama: r.nama,
        kelas: r.kelas,
        kode: r.trx,
        setor: r.setor,
        ambil: r.ambil,
        saldo: r.saldo,
      ),
    );
  }
  return LapTransModel(
    header: header,
    judul: 'LAPORAN TRANSAKSI',
    periode:
        'Periode ${fmtTgl(startDate, tglPattern)} - ${fmtTgl(endDate, tglPattern)}',
    kelasFilter: kelasFilter,
    rows: List<LapTransRow>.unmodifiable(rows),
    totalSetor: totalSetor,
    totalAmbil: totalAmbil,
    legend: reportKodeLegend,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

class RekapTabunganInputRow {
  const RekapTabunganInputRow({
    required this.isoTanggal,
    required this.trx,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final String isoTanggal;
  final String trx;
  final int setor;
  final int ambil;
  final int saldo;
}

class RekapTabunganRow {
  const RekapTabunganRow({
    required this.tanggal,
    required this.kode,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final String tanggal;
  final String kode;
  final int setor;
  final int ambil;
  final int saldo;
}

class RekapTabunganModel {
  const RekapTabunganModel({
    required this.header,
    required this.judul,
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.alamat,
    required this.rows,
    required this.totalSetor,
    required this.totalAmbil,
    required this.legend,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final String judul;
  final String nomor;
  final String nama;
  final String kelas;
  final String alamat;
  final List<RekapTabunganRow> rows;
  final int totalSetor;
  final int totalAmbil;
  final String legend;
  final DateTime printedAt;
  final String angkaPattern;
}

RekapTabunganModel buildRekapTabunganModel({
  required ReportHeaderData header,
  required int nomor,
  required String nama,
  required String kelas,
  required String alamat,
  required List<RekapTabunganInputRow> inputRows,
  required String tglPattern,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  var totalSetor = 0;
  var totalAmbil = 0;
  final rows = <RekapTabunganRow>[];
  for (final r in inputRows) {
    final dt = _safeParseDate(r.isoTanggal);
    final formattedDate = dt == null ? r.isoTanggal : fmtTgl(dt, tglPattern);
    totalSetor += r.setor;
    totalAmbil += r.ambil;
    rows.add(
      RekapTabunganRow(
        tanggal: formattedDate,
        kode: r.trx,
        setor: r.setor,
        ambil: r.ambil,
        saldo: r.saldo,
      ),
    );
  }
  return RekapTabunganModel(
    header: header,
    judul: 'REKAP TABUNGAN',
    nomor: nomor.toString(),
    nama: nama,
    kelas: kelas,
    alamat: alamat,
    rows: List<RekapTabunganRow>.unmodifiable(rows),
    totalSetor: totalSetor,
    totalAmbil: totalAmbil,
    legend: reportKodeLegend,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

class RekapKelasInputRow {
  const RekapKelasInputRow({
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.saldo,
  });

  final int nomor;
  final String nama;
  final String kelas;
  final int saldo;
}

class RekapKelasRow {
  const RekapKelasRow({
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.saldo,
  });

  final String nomor;
  final String nama;
  final String kelas;
  final int saldo;
}

class RekapKelasModel {
  const RekapKelasModel({
    required this.header,
    required this.judul,
    required this.kelasFilter,
    required this.rows,
    required this.totalSaldo,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final String judul;
  final String kelasFilter;
  final List<RekapKelasRow> rows;
  final int totalSaldo;
  final DateTime printedAt;
  final String angkaPattern;
}

RekapKelasModel buildRekapKelasModel({
  required ReportHeaderData header,
  required String kelasFilter,
  required List<RekapKelasInputRow> inputRows,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  final isAll = kelasFilter.trim().isEmpty || kelasFilter == 'Semua';
  final judul = isAll ? 'REKAP SALDO' : 'REKAP SALDO KELAS $kelasFilter';
  var totalSaldo = 0;
  final rows = <RekapKelasRow>[];
  for (final r in inputRows) {
    totalSaldo += r.saldo;
    rows.add(
      RekapKelasRow(
        nomor: r.nomor.toString(),
        nama: r.nama,
        kelas: r.kelas,
        saldo: r.saldo,
      ),
    );
  }
  return RekapKelasModel(
    header: header,
    judul: judul,
    kelasFilter: kelasFilter,
    rows: List<RekapKelasRow>.unmodifiable(rows),
    totalSaldo: totalSaldo,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

class LapBankInputRow {
  const LapBankInputRow({
    required this.no,
    required this.isoTanggal,
    required this.kode,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final int no;
  final String isoTanggal;
  final String kode;
  final int setor;
  final int ambil;
  final int saldo;
}

class LapBankRow {
  const LapBankRow({
    required this.tanggal,
    required this.no,
    required this.kode,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });

  final String tanggal;
  final String no;
  final String kode;
  final int setor;
  final int ambil;
  final int saldo;
}

class LapBankModel {
  const LapBankModel({
    required this.header,
    required this.judul,
    required this.periode,
    required this.rows,
    required this.totalSetor,
    required this.totalAmbil,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final String judul;
  final String periode;
  final List<LapBankRow> rows;
  final int totalSetor;
  final int totalAmbil;
  final DateTime printedAt;
  final String angkaPattern;
}

LapBankModel buildLaporanBankModel({
  required ReportHeaderData header,
  required DateTime startDate,
  required DateTime endDate,
  required List<LapBankInputRow> inputRows,
  required String tglPattern,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  var totalSetor = 0;
  var totalAmbil = 0;
  final rows = <LapBankRow>[];
  for (final r in inputRows) {
    final dt = _safeParseDate(r.isoTanggal);
    final formattedDate = dt == null ? r.isoTanggal : fmtTgl(dt, tglPattern);
    totalSetor += r.setor;
    totalAmbil += r.ambil;
    rows.add(
      LapBankRow(
        tanggal: formattedDate,
        no: r.no.toString(),
        kode: r.kode,
        setor: r.setor,
        ambil: r.ambil,
        saldo: r.saldo,
      ),
    );
  }
  return LapBankModel(
    header: header,
    judul: 'LAPORAN TRANSAKSI BANK',
    periode:
        'Periode ${fmtTgl(startDate, tglPattern)} - ${fmtTgl(endDate, tglPattern)}',
    rows: List<LapBankRow>.unmodifiable(rows),
    totalSetor: totalSetor,
    totalAmbil: totalAmbil,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

class LapBayarInputRow {
  const LapBayarInputRow({
    required this.isoTanggal,
    required this.noBayar,
    required this.nama,
    required this.noPinjam,
    required this.bayar,
  });

  final String isoTanggal;
  final String noBayar;
  final String nama;
  final String noPinjam;
  final int bayar;
}

class LapBayarRow {
  const LapBayarRow({
    required this.tanggal,
    required this.noBayar,
    required this.nama,
    required this.noPinjam,
    required this.bayar,
  });

  final String tanggal;
  final String noBayar;
  final String nama;
  final String noPinjam;
  final int bayar;
}

class LapBayarModel {
  const LapBayarModel({
    required this.header,
    required this.judul,
    required this.periode,
    required this.rows,
    required this.totalBayar,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final String judul;
  final String periode;
  final List<LapBayarRow> rows;
  final int totalBayar;
  final DateTime printedAt;
  final String angkaPattern;
}

LapBayarModel buildLaporanBayarModel({
  required ReportHeaderData header,
  required DateTime startDate,
  required DateTime endDate,
  required List<LapBayarInputRow> inputRows,
  required String tglPattern,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  var totalBayar = 0;
  final rows = <LapBayarRow>[];
  for (final r in inputRows) {
    final dt = _safeParseDate(r.isoTanggal);
    final formattedDate = dt == null ? r.isoTanggal : fmtTgl(dt, tglPattern);
    totalBayar += r.bayar;
    rows.add(
      LapBayarRow(
        tanggal: formattedDate,
        noBayar: r.noBayar,
        nama: r.nama,
        noPinjam: r.noPinjam,
        bayar: r.bayar,
      ),
    );
  }
  return LapBayarModel(
    header: header,
    judul: 'LAPORAN TRANSAKSI PEMBAYARAN HUTANG',
    periode:
        'Periode ${fmtTgl(startDate, tglPattern)} - ${fmtTgl(endDate, tglPattern)}',
    rows: List<LapBayarRow>.unmodifiable(rows),
    totalBayar: totalBayar,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

enum LapPinjamanFilter {
  semua('Semua', 'LAPORAN REKAPITULASI PINJAMAN'),
  lunas('Lunas', 'LAPORAN REKAPITULASI PINJAMAN (LUNAS)'),
  belumLunas('Belum Lunas', 'LAPORAN REKAPITULASI TUNGGAKAN PINJAMAN');

  const LapPinjamanFilter(this.label, this.reportTitle);

  final String label;
  final String reportTitle;
}

class LapPinjamanInputRow {
  const LapPinjamanInputRow({
    required this.kode,
    required this.namaPeminjam,
    required this.totalPinjam,
    required this.terbayar,
    required this.sisaPinjaman,
  });

  final int kode;
  final String namaPeminjam;
  final int totalPinjam;
  final int terbayar;
  final int sisaPinjaman;
}

class LapPinjamanRow {
  const LapPinjamanRow({
    required this.kode,
    required this.namaPeminjam,
    required this.totalPinjam,
    required this.terbayar,
    required this.sisaPinjaman,
  });

  final String kode;
  final String namaPeminjam;
  final int totalPinjam;
  final int terbayar;
  final int sisaPinjaman;
}

class LapPinjamanModel {
  const LapPinjamanModel({
    required this.header,
    required this.filter,
    required this.judul,
    required this.rows,
    required this.totalPinjam,
    required this.totalTerbayar,
    required this.totalSisa,
    required this.printedAt,
    required this.angkaPattern,
  });

  final ReportHeaderData header;
  final LapPinjamanFilter filter;
  final String judul;
  final List<LapPinjamanRow> rows;
  final int totalPinjam;
  final int totalTerbayar;
  final int totalSisa;
  final DateTime printedAt;
  final String angkaPattern;
}

LapPinjamanModel buildLapPinjamanModel({
  required ReportHeaderData header,
  required LapPinjamanFilter filter,
  required List<LapPinjamanInputRow> inputRows,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  var totalPinjam = 0;
  var totalTerbayar = 0;
  var totalSisa = 0;
  final rows = <LapPinjamanRow>[];
  for (final r in inputRows) {
    totalPinjam += r.totalPinjam;
    totalTerbayar += r.terbayar;
    totalSisa += r.sisaPinjaman;
    rows.add(
      LapPinjamanRow(
        kode: r.kode.toString(),
        namaPeminjam: r.namaPeminjam,
        totalPinjam: r.totalPinjam,
        terbayar: r.terbayar,
        sisaPinjaman: r.sisaPinjaman,
      ),
    );
  }
  return LapPinjamanModel(
    header: header,
    filter: filter,
    judul: filter.reportTitle,
    rows: List<LapPinjamanRow>.unmodifiable(rows),
    totalPinjam: totalPinjam,
    totalTerbayar: totalTerbayar,
    totalSisa: totalSisa,
    printedAt: printedAt ?? DateTime.now(),
    angkaPattern: angkaPattern,
  );
}

class BuktiPinjamanModel {
  const BuktiPinjamanModel({
    required this.header,
    required this.judul,
    required this.nomor,
    required this.namaPeminjam,
    required this.jumlah,
    required this.jumlahFormatted,
    required this.terbilang,
    required this.tglPinjamFormatted,
    required this.printedAt,
  });

  final ReportHeaderData header;
  final String judul;
  final String nomor;
  final String namaPeminjam;
  final int jumlah;
  final String jumlahFormatted;
  final String terbilang;
  final String tglPinjamFormatted;
  final DateTime printedAt;
}

BuktiPinjamanModel buildBuktiPinjamanModel({
  required ReportHeaderData header,
  required String nomor,
  required String namaPeminjam,
  required int jumlah,
  required String isoTanggalPinjam,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  final dt = _safeParseDate(isoTanggalPinjam) ?? DateTime.now();
  return BuktiPinjamanModel(
    header: header,
    judul: 'BUKTI PINJAMAN',
    nomor: nomor,
    namaPeminjam: namaPeminjam,
    jumlah: jumlah,
    jumlahFormatted: 'Rp ${fmtAngka(jumlah, angkaPattern)},-',
    terbilang: terbilangRupiah(jumlah),
    tglPinjamFormatted: fmtTgl(dt, 'dd-mm-yyyy'),
    printedAt: printedAt ?? DateTime.now(),
  );
}

class KwitansiModel {
  const KwitansiModel({
    required this.header,
    required this.judul,
    required this.nomor,
    required this.telahTerimaDari,
    required this.uangSejumlah,
    required this.untukPembayaran,
    required this.jumlah,
    required this.jumlahFormatted,
    required this.tglBayarFormatted,
    required this.printedAt,
  });

  final ReportHeaderData header;
  final String judul;
  final String nomor;
  final String telahTerimaDari;
  final String uangSejumlah;
  final String untukPembayaran;
  final int jumlah;
  final String jumlahFormatted;
  final String tglBayarFormatted;
  final DateTime printedAt;
}

KwitansiModel buildKwitansiModel({
  required ReportHeaderData header,
  required String nomorBayar,
  required String namaPeminjam,
  required String noPinjam,
  required String isoTanggalPinjam,
  required String isoTanggalBayar,
  required int bayar,
  required String tglPattern,
  required String angkaPattern,
  DateTime? printedAt,
}) {
  final tglPinjam = _safeParseDate(isoTanggalPinjam);
  final tglPinjamStr = tglPinjam == null
      ? isoTanggalPinjam
      : fmtTgl(tglPinjam, tglPattern);
  final tglBayar = _safeParseDate(isoTanggalBayar) ?? DateTime.now();
  return KwitansiModel(
    header: header,
    judul: 'K W I T A N S I',
    nomor: nomorBayar,
    telahTerimaDari: namaPeminjam,
    uangSejumlah: terbilangRupiah(bayar),
    untukPembayaran:
        'ANGSURAN PINJAMAN DENGAN NOMOR PINJAMAN $noPinjam TGL PINJAM $tglPinjamStr',
    jumlah: bayar,
    jumlahFormatted: 'Rp ${fmtAngka(bayar, angkaPattern)},-',
    tglBayarFormatted: fmtTgl(tglBayar, tglPattern),
    printedAt: printedAt ?? DateTime.now(),
  );
}

DateTime? _safeParseDate(String iso) {
  try {
    return fromIsoDate(iso);
  } on FormatException {
    return null;
  }
}
