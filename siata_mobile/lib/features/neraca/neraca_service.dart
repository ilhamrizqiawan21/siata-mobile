import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../bank/bank_service.dart';
import '../nasabah/nasabah_service.dart';

enum NeracaStatus { aman, defisit, surplus }

class NeracaData {
  const NeracaData({
    required this.tabungan,
    required this.bank,
    required this.totalPinjam,
    required this.terbayar,
    required this.tunggakan,
  });

  final int tabungan;
  final int bank;
  final int totalPinjam;
  final int terbayar;
  final int tunggakan;

  int get aset => bank + tunggakan;

  int get selisih => aset - tabungan;

  NeracaStatus get status {
    if (aset == tabungan) return NeracaStatus.aman;
    if (aset < tabungan) return NeracaStatus.defisit;
    return NeracaStatus.surplus;
  }

  String get statusText {
    switch (status) {
      case NeracaStatus.aman:
        return 'KEUANGAN AMAN!';
      case NeracaStatus.defisit:
        return 'WARNING! TABUNGAN DEFISIT';
      case NeracaStatus.surplus:
        return 'KEUANGAN SURPLUS';
    }
  }
}

class NeracaService {
  NeracaService(this._db);

  final AppDatabase _db;

  NeracaData compute({
    required List<NasabahRow> nasabah,
    required BankRow? lastBank,
    required List<PeminjamRow> peminjam,
  }) {
    final tabungan = nasabah.fold<int>(
      0,
      (int sum, NasabahRow r) => sum + r.saldo,
    );
    final bank = lastBank?.saldo ?? 0;
    final totalPinjam = peminjam.fold<int>(
      0,
      (int sum, PeminjamRow r) => sum + r.total,
    );
    final terbayar = peminjam.fold<int>(
      0,
      (int sum, PeminjamRow r) => sum + r.bayar,
    );
    final tunggakan = peminjam.fold<int>(
      0,
      (int sum, PeminjamRow r) => sum + r.sisa,
    );
    return NeracaData(
      tabungan: tabungan,
      bank: bank,
      totalPinjam: totalPinjam,
      terbayar: terbayar,
      tunggakan: tunggakan,
    );
  }

  Future<NeracaData> load() async {
    final nasabah = await _db.nasabahDao.getAll();
    final lastBank = await _db.bankDao.last();
    final peminjam = await _db.peminjamDao.getAll();
    return compute(nasabah: nasabah, lastBank: lastBank, peminjam: peminjam);
  }
}

final Provider<NeracaService> neracaServiceProvider = Provider<NeracaService>(
  (Ref ref) => NeracaService(ref.watch(databaseProvider)),
);

final StreamProvider<List<PeminjamRow>> _peminjamListProvider =
    StreamProvider<List<PeminjamRow>>(
      (Ref ref) => ref.watch(databaseProvider).peminjamDao.watchAll(),
    );

final Provider<NeracaData> neracaDataProvider = Provider<NeracaData>((Ref ref) {
  final svc = ref.watch(neracaServiceProvider);
  final nasabah = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
  final bankRows = ref.watch(bankListProvider).value ?? <BankRow>[];
  final peminjam = ref.watch(_peminjamListProvider).value ?? <PeminjamRow>[];
  return svc.compute(
    nasabah: nasabah,
    lastBank: bankRows.isEmpty ? null : bankRows.last,
    peminjam: peminjam,
  );
});
