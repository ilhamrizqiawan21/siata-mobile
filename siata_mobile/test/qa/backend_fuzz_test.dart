import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/nasabah/nasabah_service.dart';
import 'package:siata_mobile/features/tabungan/transaksi_service.dart';

void main() {
  test('random mixed transactions keep every invariant', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final nas = NasabahService(db);
    final trx = TransaksiService(db);
    for (var n = 1; n <= 6; n++) {
      final r = await nas.tambah(
        nomor: n,
        nama: 'N$n',
        kelas: '1A',
        alamat: 'x',
      );
      expect(r, isA<Ok<void>>());
    }
    final rnd = Random(42);
    final errors = <String>[];
    var ok = 0;
    var err = 0;
    for (var batch = 0; batch < 40; batch++) {
      final futures = <Future<Result<int>>>[];
      for (var i = 0; i < 10; i++) {
        final kode = <KodeTrx>[
          KodeTrx.setoran,
          KodeTrx.setoran,
          KodeTrx.penarikan,
          KodeTrx.koreksi,
        ][rnd.nextInt(4)];
        var jumlah = (rnd.nextInt(500) + 1) * 1000;
        if (kode == KodeTrx.koreksi && rnd.nextBool()) jumlah = -jumlah;
        futures.add(
          trx.simpan(
            nomor: rnd.nextInt(7) + 1, // 7 does not exist
            tanggal: DateTime(2026, 12, 6),
            kode: kode,
            jumlah: jumlah,
            teller: 'T',
          ),
        );
      }
      final res = await Future.wait(futures);
      for (final r in res) {
        if (r is Ok<int>) {
          ok++;
        } else {
          err++;
        }
      }
    }
    expect(errors, isEmpty);
    expect(ok, greaterThan(100));
    expect(err, greaterThan(0));

    final rows = await db.select(db.transaksiTable).get();
    final urut = rows.map((e) => e.urut).toList();
    expect(urut.toSet().length, urut.length, reason: 'URUT harus unik');

    final all = await db.nasabahDao.getAll();
    for (final n in all) {
      expect(n.saldo, greaterThanOrEqualTo(0), reason: 'saldo ${n.nomor}');
      final mine = rows.where((e) => e.nomor == n.nomor).toList()
        ..sort((a, b) => a.urut.compareTo(b.urut));
      if (mine.isNotEmpty) {
        expect(
          n.saldo,
          mine.last.saldo,
          reason: 'saldo=trx terakhir ${n.nomor}',
        );
      }
      // running balance consistency
      var run = 0;
      for (final t in mine) {
        run += t.setor - t.ambil;
        expect(t.saldo, run, reason: 'running saldo ${n.nomor} ${t.urut}');
      }
    }
    await nas.repairSaldo();
    final after = await db.nasabahDao.getAll();
    for (var i = 0; i < all.length; i++) {
      expect(after[i].saldo, all[i].saldo, reason: 'repair mengubah saldo');
    }
  });
}
