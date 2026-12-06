import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../tabungan/transaksi_service.dart';

final Provider<CetakService> cetakServiceProvider = Provider<CetakService>((
  Ref ref,
) {
  return CetakService(ref.watch(databaseProvider));
});

enum MasterBukuFilterMode { semua, kelas, nomor }

class BukuTabunganRow {
  const BukuTabunganRow({
    required this.lineNumber,
    required this.tanggal,
    required this.kodeTrx,
    required this.setor,
    required this.ambil,
    required this.saldo,
    required this.paraf,
  });

  final int lineNumber;
  final String tanggal;
  final String kodeTrx;
  final String setor;
  final String ambil;
  final String saldo;
  final String paraf;
}

class PrintBukuModel {
  const PrintBukuModel({
    required this.nasabah,
    required this.settings,
    required this.rows,
  });

  final NasabahRow nasabah;
  final PrintSettings settings;
  final List<BukuTabunganRow> rows;
}

class MasterIdentitasItem {
  const MasterIdentitasItem({
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.alamat,
    required this.sekolah,
  });

  final int nomor;
  final String nama;
  final String kelas;
  final String alamat;
  final String sekolah;
}

class MasterBukuPreview {
  const MasterBukuPreview({
    required this.items,
    required this.settings,
    required this.instansi,
    required this.alamatInstansi,
    required this.telponInstansi,
    this.lastTrxTimeText,
    this.lastTrxSummaryText,
  });

  final List<MasterIdentitasItem> items;
  final PrintSettings settings;
  final String instansi;
  final String alamatInstansi;
  final String telponInstansi;
  final String? lastTrxTimeText;
  final String? lastTrxSummaryText;
}

class StrukModel {
  const StrukModel({
    required this.instansi,
    required this.alamat,
    required this.telpon,
    required this.waktu,
    required this.noTransaksi,
    required this.noRekening,
    required this.nama,
    required this.jenis,
    required this.saldoAwal,
    required this.jumlah,
    required this.biayaAdm,
    required this.saldoAkhir,
    required this.teller,
    required this.settings,
  });

  final String instansi;
  final String alamat;
  final String telpon;
  final String waktu;
  final String noTransaksi;
  final int noRekening;
  final String nama;
  final String jenis;
  final int saldoAwal;
  final int jumlah;
  final int biayaAdm;
  final int saldoAkhir;
  final String teller;
  final PrintSettings settings;
}

/// Pure business logic for Buku Tabungan, Master Buku, and Struk printing.
class CetakService {
  CetakService(this._db, {Future<PrintSettings> Function()? loadPrintSettings})
    : _loadPrintSettings = loadPrintSettings ?? PrintSettings.load;

  final AppDatabase _db;
  final Future<PrintSettings> Function() _loadPrintSettings;

  /// Validates starting line number (`TXTNO`) against `1..maxLines` (`M2`).
  static Result<int> validateStartLine(int? line, int maxLines) {
    final upper = maxLines < 1 ? 1 : maxLines;
    if (line == null || line < 1 || line > upper) {
      return Err<int>(
        'Error',
        'NOMOR Salah, isi dengan angka 1 sampai dengan $upper',
      );
    }
    return Ok<int>(line);
  }

  /// Formats a single [TransaksiRow] into passbook columns according to [settings].
  static BukuTabunganRow formatBukuRow({
    required int lineNumber,
    required TransaksiRow trx,
    required PrintSettings settings,
  }) {
    final dateStr = fmtTgl(fromIsoDate(trx.tanggal), settings.tgl);
    final setorStr = trx.setor == 0 ? '-' : fmtAngka(trx.setor, settings.angka);
    final ambilStr = trx.ambil == 0 ? '-' : fmtAngka(trx.ambil, settings.angka);
    final saldoStr = fmtAngka(trx.saldo, settings.angka);
    final parafStr = trx.teller.trim().isEmpty ? '-' : trx.teller.trim();
    return BukuTabunganRow(
      lineNumber: lineNumber,
      tanggal: dateStr,
      kodeTrx: trx.trx,
      setor: setorStr,
      ambil: ambilStr,
      saldo: saldoStr,
      paraf: parafStr,
    );
  }

  /// Trims the dashed separator line to fit [paperWidthMm] at [fontSize].
  static String formatStrukDivider({
    required double paperWidthMm,
    required int leftOffsetMm,
    double fontSize = 8,
  }) {
    const base = '--------------------------------------------------------';
    final usableMm = (paperWidthMm - leftOffsetMm - 4).clamp(20.0, 80.0);
    // Courier character width ~0.6 * fontSize pt; 1 mm = 72 / 25.4 pt.
    final usablePt = usableMm * (72.0 / 25.4);
    final charWidthPt = fontSize * 0.6;
    final maxChars = (usablePt / charWidthPt).floor().clamp(10, base.length);
    return base.substring(0, maxChars);
  }

  Future<Result<PrintBukuModel>> buildPrintBukuModel({
    required int? nomor,
    required int? startLine,
    required bool terbaru,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (nomor == null) {
      return const Err<PrintBukuModel>(
        'Nomor Salah',
        'Silahkan ketik nomor nasabah',
      );
    }
    final nasabah = await _db.nasabahDao.byId(nomor);
    if (nasabah == null) {
      return const Err<PrintBukuModel>('Nomor Salah', 'Data tidak ditemukan!');
    }

    final settings = await _loadPrintSettings();
    final lineCheck = validateStartLine(startLine, settings.m2);
    if (lineCheck case Err<int>(:final judul, :final pesan)) {
      return Err<PrintBukuModel>(judul, pesan);
    }
    final firstLine = (lineCheck as Ok<int>).value;

    final allTrx = await _db.transaksiDao.watchByNomor(nomor).first;
    final List<TransaksiRow> selected;
    if (terbaru) {
      // TODO(spec): TRANSAKSI has no printed-flag column; "Print Transaksi
      // Terbaru" prints the latest transaction row for this customer.
      selected = allTrx.isEmpty
          ? <TransaksiRow>[]
          : <TransaksiRow>[allTrx.last];
    } else {
      final startIso = startDate == null ? null : toIsoDate(startDate);
      final endIso = endDate == null ? null : toIsoDate(endDate);
      selected = allTrx.where((TransaksiRow t) {
        if (startIso != null && t.tanggal.compareTo(startIso) < 0) return false;
        if (endIso != null && t.tanggal.compareTo(endIso) > 0) return false;
        return true;
      }).toList();
    }

    if (selected.isEmpty) {
      // TODO(spec): original FRMPRINT has no empty-transactions message;
      // conservative guard.
      return const Err<PrintBukuModel>(
        'Info',
        'Tidak ada transaksi untuk dicetak.',
      );
    }

    final rows = <BukuTabunganRow>[];
    for (var i = 0; i < selected.length; i++) {
      final lineNo = firstLine + i;
      if (lineNo > settings.m2) {
        // Stop at M2 (batas nomor baris terakhir).
        break;
      }
      rows.add(
        formatBukuRow(lineNumber: lineNo, trx: selected[i], settings: settings),
      );
    }

    return Ok<PrintBukuModel>(
      PrintBukuModel(nasabah: nasabah, settings: settings, rows: rows),
    );
  }

  Future<Result<MasterBukuPreview>> loadMasterBukuPreview({
    required MasterBukuFilterMode mode,
    String? kelas,
    int? nomor,
  }) async {
    final settings = await _loadPrintSettings();
    final settingRows = await _db.settingDao.getAll();
    final settingRow = settingRows.isEmpty ? null : settingRows.first;
    final instansi = (settingRow?.instansi ?? '').trim().isEmpty
        ? 'SIATA GARUDA'
        : settingRow!.instansi.trim();
    final alamatInstansi = (settingRow?.alamat ?? '').trim();
    final telponInstansi = (settingRow?.telpon ?? '').trim();
    final sekolah = settings.sekolah.trim().isNotEmpty
        ? settings.sekolah.trim()
        : instansi;

    final allNasabah = await _db.nasabahDao.getAll();
    final List<NasabahRow> matched;
    switch (mode) {
      case MasterBukuFilterMode.semua:
        matched = allNasabah;
      case MasterBukuFilterMode.kelas:
        final k = (kelas ?? '').trim();
        matched = allNasabah.where((NasabahRow n) => n.kelas == k).toList();
      case MasterBukuFilterMode.nomor:
        if (nomor == null) {
          return const Err<MasterBukuPreview>(
            'Nomor Salah',
            'Silahkan ketik nomor nasabah',
          );
        }
        matched = allNasabah.where((NasabahRow n) => n.nomor == nomor).toList();
        if (matched.isEmpty) {
          return const Err<MasterBukuPreview>(
            'Nomor Salah',
            'Data tidak ditemukan!',
          );
        }
    }

    String? lastTrxTimeText;
    String? lastTrxSummaryText;
    if (matched.length == 1) {
      final trxs = await _db.transaksiDao
          .watchByNomor(matched.first.nomor)
          .first;
      if (trxs.isNotEmpty) {
        final last = trxs.last;
        final dt = fromIsoDate(last.tanggal);
        final dateStr = fmtTgl(dt, 'dd/mm/yyyy');
        // TODO(spec): TRANSAKSI.TANGGAL stores date only (yyyy-MM-dd) without
        // time-of-day, so '@ 00:00:00' is used as a placeholder.
        lastTrxTimeText = '$dateStr @ 00:00:00';
        final kode = KodeTrx.fromCode(last.trx);
        final nominal = last.setor != 0 ? last.setor : last.ambil;
        lastTrxSummaryText =
            '${kode?.label ?? last.trx} : Rp ${fmtRp(nominal)}';
      } else {
        lastTrxSummaryText = 'SETORAN : Rp 0';
      }
    }

    final items = matched
        .map(
          (NasabahRow n) => MasterIdentitasItem(
            nomor: n.nomor,
            nama: n.nama,
            kelas: n.kelas,
            alamat: n.alamat,
            sekolah: sekolah,
          ),
        )
        .toList();

    return Ok<MasterBukuPreview>(
      MasterBukuPreview(
        items: items,
        settings: settings,
        instansi: instansi,
        alamatInstansi: alamatInstansi,
        telponInstansi: telponInstansi,
        lastTrxTimeText: lastTrxTimeText,
        lastTrxSummaryText: lastTrxSummaryText,
      ),
    );
  }

  Future<Result<StrukModel>> buildStrukModel({
    int? nomor,
    String? urut,
    required String teller,
    DateTime? now,
  }) async {
    final settings = await _loadPrintSettings();
    final settingRows = await _db.settingDao.getAll();
    final settingRow = settingRows.isEmpty ? null : settingRows.first;
    final instansi = (settingRow?.instansi ?? '').trim().isEmpty
        ? 'SIATA GARUDA'
        : settingRow!.instansi.trim();

    final allTrx = await _db.transaksiDao.getAll();
    TransaksiRow? target;
    if (urut != null && urut.trim().isNotEmpty) {
      for (final t in allTrx.reversed) {
        if (t.urut == urut.trim()) {
          target = t;
          break;
        }
      }
    }
    if (target == null && nomor != null) {
      for (final t in allTrx.reversed) {
        if (t.nomor == nomor) {
          target = t;
          break;
        }
      }
    }
    if (target == null && nomor == null && allTrx.isNotEmpty) {
      target = allTrx.last;
    }

    if (target == null) {
      return const Err<StrukModel>(
        'Data Kosong',
        'Transaksi tidak ditemukan untuk dicetak.',
      );
    }

    final nasabah = await _db.nasabahDao.byId(target.nomor);
    final kode = KodeTrx.fromCode(target.trx);
    final saldoAkhir = target.saldo;
    final saldoAwal = saldoAkhir - target.setor + target.ambil;
    final jumlah = target.setor != 0 ? target.setor : target.ambil;
    final biayaAdm = kode == KodeTrx.adm ? target.ambil : 0;

    final trxDate = fromIsoDate(target.tanggal);
    // TODO(spec): TRANSAKSI.TANGGAL stores date only without time-of-day;
    // struk time uses current print clock.
    final clock = now ?? DateTime.now();
    final timeStr =
        '${clock.hour.toString().padLeft(2, '0')}:${clock.minute.toString().padLeft(2, '0')}:${clock.second.toString().padLeft(2, '0')}';
    final waktu = '${fmtTgl(trxDate, settings.tgl)} $timeStr';

    final effectiveTeller = target.teller.trim().isNotEmpty
        ? target.teller.trim()
        : (teller.trim().isEmpty ? '-' : teller.trim());

    return Ok<StrukModel>(
      StrukModel(
        instansi: instansi,
        alamat: (settingRow?.alamat ?? '').trim(),
        telpon: (settingRow?.telpon ?? '').trim(),
        waktu: waktu,
        noTransaksi: target.urut,
        noRekening: target.nomor,
        nama: nasabah?.nama ?? '-',
        jenis: kode?.label ?? target.trx,
        saldoAwal: saldoAwal,
        jumlah: jumlah,
        biayaAdm: biayaAdm,
        saldoAkhir: saldoAkhir,
        teller: effectiveTeller,
        settings: settings,
      ),
    );
  }
}
