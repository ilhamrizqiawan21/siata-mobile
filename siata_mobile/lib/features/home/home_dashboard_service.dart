import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../tabungan/transaksi_service.dart';

class HomeActivityItem {
  const HomeActivityItem({
    required this.urut,
    required this.kode,
    required this.nama,
    required this.isoTanggal,
    required this.jumlah,
  });

  final String urut;
  final KodeTrx kode;
  final String nama;
  final String isoTanggal;
  final int jumlah;

  bool get isInflow => kode == KodeTrx.setoran || kode == KodeTrx.koreksi;

  String get shortLabel {
    switch (kode) {
      case KodeTrx.setoran:
        return 'Setoran';
      case KodeTrx.penarikan:
        return 'Penarikan';
      case KodeTrx.koreksi:
        return 'Koreksi';
      case KodeTrx.adm:
        return 'Biaya Adm';
      case KodeTrx.tutupBuku:
        return 'Tutup Buku';
    }
  }
}

class HomeDashboardData {
  const HomeDashboardData({
    required this.totalSaldo,
    required this.nasabahCount,
    required this.kelasCount,
    required this.todaySetoran,
    required this.todayPenarikan,
    required this.recentActivities,
  });

  static const HomeDashboardData empty = HomeDashboardData(
    totalSaldo: 0,
    nasabahCount: 0,
    kelasCount: 0,
    todaySetoran: 0,
    todayPenarikan: 0,
    recentActivities: <HomeActivityItem>[],
  );

  final int totalSaldo;
  final int nasabahCount;
  final int kelasCount;
  final int todaySetoran;
  final int todayPenarikan;
  final List<HomeActivityItem> recentActivities;
}

class HomeDashboardService {
  const HomeDashboardService._();

  static HomeDashboardData aggregate({
    required List<NasabahRow> nasabah,
    required List<KelasRow> kelas,
    required List<TransaksiRow> transaksi,
    DateTime? now,
  }) {
    final totalSaldo = nasabah.fold<int>(
      0,
      (int sum, NasabahRow r) => sum + r.saldo,
    );
    final nasabahNames = <int, String>{
      for (final r in nasabah) r.nomor: r.nama,
    };

    final isoToday = toIsoDate(now ?? DateTime.now());
    var todaySetoran = 0;
    var todayPenarikan = 0;
    for (final t in transaksi) {
      if (t.tanggal == isoToday) {
        if (t.trx == KodeTrx.setoran.code) {
          todaySetoran += t.setor;
        } else if (t.trx == KodeTrx.penarikan.code) {
          todayPenarikan += t.ambil;
        }
      }
    }

    final sorted = List<TransaksiRow>.of(transaksi)
      ..sort((TransaksiRow a, TransaksiRow b) => b.urut.compareTo(a.urut));
    final recent = <HomeActivityItem>[];
    for (final t in sorted.take(5)) {
      final kode = KodeTrx.fromCode(t.trx) ?? KodeTrx.setoran;
      final nama = nasabahNames[t.nomor] ?? 'Nasabah #${t.nomor}';
      final amount = t.setor > 0 ? t.setor : t.ambil;
      recent.add(
        HomeActivityItem(
          urut: t.urut,
          kode: kode,
          nama: nama,
          isoTanggal: t.tanggal,
          jumlah: amount,
        ),
      );
    }

    return HomeDashboardData(
      totalSaldo: totalSaldo,
      nasabahCount: nasabah.length,
      kelasCount: kelas.length,
      todaySetoran: todaySetoran,
      todayPenarikan: todayPenarikan,
      recentActivities: recent,
    );
  }
}

final StreamProvider<List<NasabahRow>> _homeNasabahProvider =
    StreamProvider<List<NasabahRow>>(
      (Ref ref) => ref.watch(databaseProvider).nasabahDao.watchAll(),
    );

final StreamProvider<List<KelasRow>> _homeKelasProvider =
    StreamProvider<List<KelasRow>>(
      (Ref ref) => ref.watch(databaseProvider).kelasDao.watchAll(),
    );

final StreamProvider<List<TransaksiRow>> _homeTransaksiProvider =
    StreamProvider<List<TransaksiRow>>(
      (Ref ref) => ref.watch(databaseProvider).transaksiDao.watchAll(),
    );

final Provider<HomeDashboardData> homeDashboardProvider =
    Provider<HomeDashboardData>((Ref ref) {
      final nasabah =
          ref.watch(_homeNasabahProvider).value ?? const <NasabahRow>[];
      final kelas = ref.watch(_homeKelasProvider).value ?? const <KelasRow>[];
      final transaksi =
          ref.watch(_homeTransaksiProvider).value ?? const <TransaksiRow>[];
      return HomeDashboardService.aggregate(
        nasabah: nasabah,
        kelas: kelas,
        transaksi: transaksi,
      );
    });
