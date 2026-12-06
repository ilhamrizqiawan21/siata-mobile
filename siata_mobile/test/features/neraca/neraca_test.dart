import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/neraca/neraca_screen.dart';
import 'package:siata_mobile/features/neraca/neraca_service.dart';

void main() {
  group('NeracaService', () {
    late AppDatabase db;
    late NeracaService svc;

    setUp(() {
      db = AppDatabase.memory();
      svc = NeracaService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('computes AMAN, DEFISIT, and SURPLUS statuses accurately', () async {
      await db.nasabahDao.insertRow(
        NasabahTableCompanion.insert(
          nomor: const Value<int>(1),
          nama: 'A',
          saldo: const Value<int>(100000),
        ),
      );
      await db.peminjamDao.insertRow(
        PeminjamTableCompanion.insert(
          nomor: const Value<int>(1),
          nama: 'P1',
          total: const Value<int>(50000),
          bayar: const Value<int>(20000),
          sisa: const Value<int>(30000),
        ),
      );

      // 1) DEFISIT: bank 50.000 + tunggakan 30.000 = 80.000 < tabungan 100.000
      await db.bankDao.insertRow(
        BankTableCompanion.insert(
          no: const Value<int>(1),
          tanggal: '2026-12-06',
          kode: 'SETORAN',
          setor: const Value<int>(50000),
          saldo: 50000,
        ),
      );
      final defisit = await svc.load();
      expect(defisit.status, NeracaStatus.defisit);
      expect(defisit.statusText, 'WARNING! TABUNGAN DEFISIT');
      expect(defisit.tabungan, 100000);
      expect(defisit.bank, 50000);
      expect(defisit.totalPinjam, 50000);
      expect(defisit.terbayar, 20000);
      expect(defisit.tunggakan, 30000);
      expect(defisit.selisih, -20000);

      // 2) AMAN: bank 70.000 + tunggakan 30.000 = 100.000 == tabungan 100.000
      await db.bankDao.insertRow(
        BankTableCompanion.insert(
          no: const Value<int>(2),
          tanggal: '2026-12-06',
          kode: 'SETORAN',
          setor: const Value<int>(20000),
          saldo: 70000,
        ),
      );
      final aman = await svc.load();
      expect(aman.status, NeracaStatus.aman);
      expect(aman.statusText, 'KEUANGAN AMAN!');
      expect(aman.selisih, 0);

      // 3) SURPLUS: bank 85.000 + tunggakan 30.000 = 115.000 > tabungan 100.000
      await db.bankDao.insertRow(
        BankTableCompanion.insert(
          no: const Value<int>(3),
          tanggal: '2026-12-06',
          kode: 'BUNGA BANK',
          setor: const Value<int>(15000),
          saldo: 85000,
        ),
      );
      final surplus = await svc.load();
      expect(surplus.status, NeracaStatus.surplus);
      expect(surplus.statusText, 'KEUANGAN SURPLUS');
      expect(surplus.selisih, 15000);
    });
  });

  testWidgets('NeracaScreen displays labels, values, and blinks on DEFISIT', (
    tester,
  ) async {
    final db = AppDatabase.memory();
    await db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: const Value<int>(1),
        nama: 'Budi',
        saldo: const Value<int>(100000),
      ),
    );
    await db.bankDao.insertRow(
      BankTableCompanion.insert(
        no: const Value<int>(1),
        tanggal: '2026-12-06',
        kode: 'SETORAN',
        setor: const Value<int>(40000),
        saldo: 40000,
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildAppTheme(null),
          home: const NeracaScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Neraca Keuangan'), findsOneWidget);
    expect(find.text('WARNING! TABUNGAN DEFISIT'), findsOneWidget);
    expect(find.text('Tabungan'), findsOneWidget);
    expect(find.text('Bank'), findsOneWidget);
    expect(find.text('Selisih'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Terbayar'), findsOneWidget);
    expect(find.text('Tunggakan'), findsOneWidget);
    expect(find.text('100.000'), findsOneWidget);
    expect(find.text('40.000'), findsOneWidget);
    expect(find.text('-60.000'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}
