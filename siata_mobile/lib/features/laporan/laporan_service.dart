import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import 'laporan_models.dart';

/// Reads report datasets and maps DB rows into pure [laporan_models].
class LaporanService {
  LaporanService(
    this._db, {
    Future<PrintSettings> Function()? loadPrintSettings,
    Future<Uint8List?> Function()? loadFallbackLogo,
  }) : _loadPrintSettings = loadPrintSettings ?? PrintSettings.load,
       _loadFallbackLogo = loadFallbackLogo ?? _defaultAssetLogo;

  final AppDatabase _db;
  final Future<PrintSettings> Function() _loadPrintSettings;
  final Future<Uint8List?> Function() _loadFallbackLogo;

  static Future<Uint8List?> _defaultAssetLogo() async {
    try {
      final data = await rootBundle.load('assets/images/LOGO SIATA.jpg');
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<ReportHeaderData> loadHeader() async {
    final settings = await _db.settingDao.getAll();
    final row = settings.isEmpty ? null : settings.first;
    Uint8List? logoBytes;
    final logoPath = (row?.logo ?? '').trim();
    if (logoPath.isNotEmpty) {
      if (logoPath.startsWith('assets/')) {
        try {
          final data = await rootBundle.load(logoPath);
          logoBytes = data.buffer.asUint8List();
        } catch (_) {}
      } else {
        try {
          final file = File(logoPath);
          if (await file.exists()) {
            logoBytes = await file.readAsBytes();
          }
        } catch (_) {}
      }
    }
    logoBytes ??= await _loadFallbackLogo();
    final instansi = (row?.instansi ?? '').trim();
    return ReportHeaderData(
      instansi: instansi.isEmpty ? 'SIATA GARUDA' : instansi,
      alamat: (row?.alamat ?? '').trim(),
      telpon: (row?.telpon ?? '').trim(),
      logoBytes: logoBytes,
    );
  }

  Future<List<String>> listKelasNames() async {
    final rows = await _db.kelasDao.getAll();
    return rows.map((KelasRow r) => r.kelas).toList();
  }

  Future<LapTransModel> buildLapTrans({
    required DateTime startDate,
    required DateTime endDate,
    String kelasFilter = 'Semua',
  }) async {
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final startIso = toIsoDate(startDate);
    final endIso = toIsoDate(endDate);

    final trxRows = await _db.transaksiDao.getAll();
    final nasabahRows = await _db.nasabahDao.getAll();
    final nasabahByNomor = <int, NasabahRow>{
      for (final n in nasabahRows) n.nomor: n,
    };

    final filtered = <LapTransInputRow>[];
    final sorted = List<TransaksiRow>.from(trxRows)
      ..sort((TransaksiRow a, TransaksiRow b) {
        final cmp = a.tanggal.compareTo(b.tanggal);
        return cmp != 0 ? cmp : a.urut.compareTo(b.urut);
      });

    for (final t in sorted) {
      if (t.tanggal.compareTo(startIso) < 0 ||
          t.tanggal.compareTo(endIso) > 0) {
        continue;
      }
      final nasabah = nasabahByNomor[t.nomor];
      final kelas = nasabah?.kelas ?? '';
      if (kelasFilter != 'Semua' && kelas != kelasFilter) {
        continue;
      }
      filtered.add(
        LapTransInputRow(
          isoTanggal: t.tanggal,
          nomor: t.nomor,
          nama: nasabah?.nama ?? '-',
          kelas: kelas,
          trx: t.trx,
          setor: t.setor,
          ambil: t.ambil,
          saldo: t.saldo,
        ),
      );
    }

    return buildLaporanTransaksiModel(
      header: header,
      startDate: startDate,
      endDate: endDate,
      kelasFilter: kelasFilter,
      inputRows: filtered,
      tglPattern: prefs.tgl,
      angkaPattern: prefs.angka,
    );
  }

  Future<Result<RekapTabunganModel>> buildRekapTabungan(String rawNomor) async {
    final clean = rawNomor.trim();
    if (clean.isEmpty) {
      return const Err<RekapTabunganModel>('Error', 'Nomor belum di isi!');
    }
    final nomor = int.tryParse(clean);
    if (nomor == null) {
      // TODO(spec): conservative guard when entered nomor is not numeric.
      return const Err<RekapTabunganModel>(
        'Error',
        'Data nasabah tidak ditemukan!',
      );
    }
    final nasabah = await _db.nasabahDao.byId(nomor);
    if (nasabah == null) {
      // TODO(spec): conservative guard when entered nomor does not exist in NASABAH.
      return const Err<RekapTabunganModel>(
        'Error',
        'Data nasabah tidak ditemukan!',
      );
    }

    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final allTrx = await _db.transaksiDao.getAll();
    final rows = allTrx.where((TransaksiRow t) => t.nomor == nomor).toList()
      ..sort((TransaksiRow a, TransaksiRow b) {
        final cmp = a.tanggal.compareTo(b.tanggal);
        return cmp != 0 ? cmp : a.urut.compareTo(b.urut);
      });

    return Ok<RekapTabunganModel>(
      buildRekapTabunganModel(
        header: header,
        nomor: nasabah.nomor,
        nama: nasabah.nama,
        kelas: nasabah.kelas,
        alamat: nasabah.alamat,
        inputRows: rows
            .map(
              (TransaksiRow t) => RekapTabunganInputRow(
                isoTanggal: t.tanggal,
                trx: t.trx,
                setor: t.setor,
                ambil: t.ambil,
                saldo: t.saldo,
              ),
            )
            .toList(),
        tglPattern: prefs.tgl,
        angkaPattern: prefs.angka,
      ),
    );
  }

  Future<RekapKelasModel> buildRekapKelas(String kelasFilter) async {
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final allNasabah = await _db.nasabahDao.getAll();
    final isAll = kelasFilter.trim().isEmpty || kelasFilter == 'Semua';
    final filtered =
        (isAll
                ? allNasabah
                : allNasabah.where((NasabahRow n) => n.kelas == kelasFilter))
            .map(
              (NasabahRow n) => RekapKelasInputRow(
                nomor: n.nomor,
                nama: n.nama,
                kelas: n.kelas,
                saldo: n.saldo,
              ),
            )
            .toList();

    return buildRekapKelasModel(
      header: header,
      kelasFilter: kelasFilter,
      inputRows: filtered,
      angkaPattern: prefs.angka,
    );
  }

  Future<LapBankModel> buildLapBank({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final startIso = toIsoDate(startDate);
    final endIso = toIsoDate(endDate);
    final allBank = await _db.bankDao.getAll();
    final filtered =
        allBank
            .where(
              (BankRow b) =>
                  b.tanggal.compareTo(startIso) >= 0 &&
                  b.tanggal.compareTo(endIso) <= 0,
            )
            .toList()
          ..sort((BankRow a, BankRow b) {
            final cmp = a.tanggal.compareTo(b.tanggal);
            return cmp != 0 ? cmp : a.no.compareTo(b.no);
          });

    return buildLaporanBankModel(
      header: header,
      startDate: startDate,
      endDate: endDate,
      inputRows: filtered
          .map(
            (BankRow b) => LapBankInputRow(
              no: b.no,
              isoTanggal: b.tanggal,
              kode: b.kode,
              setor: b.setor,
              ambil: b.ambil,
              saldo: b.saldo,
            ),
          )
          .toList(),
      tglPattern: prefs.tgl,
      angkaPattern: prefs.angka,
    );
  }

  Future<LapBayarModel> buildLapBayar({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final startIso = toIsoDate(startDate);
    final endIso = toIsoDate(endDate);

    // Explicit JOIN PEMINJAM ON PEMINJAM.NOMOR = PEMBAYARAN.KODE (ARCHITECTURE §11)
    // replacing the broken VB6 cartesian join.
    final p = _db.pembayaranTable;
    final b = _db.peminjamTable;
    final query =
        _db.select(p).join(<Join<HasResultSet, dynamic>>[
            innerJoin(b, b.nomor.equalsExp(p.kode)),
          ])
          ..where(
            p.tanggal.isBiggerOrEqualValue(startIso) &
                p.tanggal.isSmallerOrEqualValue(endIso),
          )
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(p.tanggal),
            OrderingTerm.asc(p.no),
          ]);

    final joined = await query.get();
    final inputRows = joined.map((TypedResult row) {
      final bayar = row.readTable(p);
      final peminjam = row.readTable(b);
      return LapBayarInputRow(
        isoTanggal: bayar.tanggal,
        noBayar: bayar.no,
        nama: peminjam.nama,
        noPinjam: bayar.noTrans,
        bayar: bayar.setoran,
      );
    }).toList();

    return buildLaporanBayarModel(
      header: header,
      startDate: startDate,
      endDate: endDate,
      inputRows: inputRows,
      tglPattern: prefs.tgl,
      angkaPattern: prefs.angka,
    );
  }

  Future<LapPinjamanModel> buildLapPinjaman(LapPinjamanFilter filter) async {
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    final allBorrowers = await _db.peminjamDao.getAll();
    final filtered = allBorrowers.where((PeminjamRow p) {
      switch (filter) {
        case LapPinjamanFilter.semua:
          return true;
        case LapPinjamanFilter.lunas:
          return p.sisa == 0;
        case LapPinjamanFilter.belumLunas:
          return p.sisa != 0;
      }
    }).toList();

    return buildLapPinjamanModel(
      header: header,
      filter: filter,
      inputRows: filtered
          .map(
            (PeminjamRow p) => LapPinjamanInputRow(
              kode: p.nomor,
              namaPeminjam: p.nama,
              totalPinjam: p.total,
              terbayar: p.bayar,
              sisaPinjaman: p.sisa,
            ),
          )
          .toList(),
      angkaPattern: prefs.angka,
    );
  }

  Future<Result<BuktiPinjamanModel>> buildBuktiPinjaman(String noPinjam) async {
    final loan = await _db.pinjamanDao.byId(noPinjam);
    if (loan == null) {
      // TODO(spec): guard if loan record cannot be found for printing.
      return const Err<BuktiPinjamanModel>(
        'Error',
        'Data pinjaman tidak ditemukan!',
      );
    }
    final borrower = await _db.peminjamDao.byId(loan.kodePeminjam);
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    return Ok<BuktiPinjamanModel>(
      buildBuktiPinjamanModel(
        header: header,
        nomor: loan.no,
        namaPeminjam: borrower?.nama ?? '-',
        jumlah: loan.pinjaman,
        isoTanggalPinjam: loan.tanggal,
        angkaPattern: prefs.angka,
      ),
    );
  }

  Future<Result<KwitansiModel>> buildKwitansi(String noBayar) async {
    final payment = await _db.pembayaranDao.byId(noBayar);
    if (payment == null) {
      // TODO(spec): guard if payment record cannot be found for printing.
      return const Err<KwitansiModel>(
        'Error',
        'Data pembayaran tidak ditemukan!',
      );
    }
    final borrower = await _db.peminjamDao.byId(payment.kode);
    final loan = await _db.pinjamanDao.byId(payment.noTrans);
    final header = await loadHeader();
    final prefs = await _loadPrintSettings();
    return Ok<KwitansiModel>(
      buildKwitansiModel(
        header: header,
        nomorBayar: payment.no,
        namaPeminjam: borrower?.nama ?? '-',
        noPinjam: payment.noTrans,
        isoTanggalPinjam: loan?.tanggal ?? payment.tanggal,
        isoTanggalBayar: payment.tanggal,
        bayar: payment.setoran,
        tglPattern: prefs.tgl,
        angkaPattern: prefs.angka,
      ),
    );
  }
}

final Provider<LaporanService> laporanServiceProvider =
    Provider<LaporanService>((Ref ref) {
      return LaporanService(ref.watch(databaseProvider));
    });
