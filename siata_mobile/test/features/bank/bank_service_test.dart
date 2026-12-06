import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/bank/bank_screen.dart';
import 'package:siata_mobile/features/bank/bank_service.dart';

void _expectOk(Result<int> res, int expected) {
  expect(res, isA<Ok<int>>().having((Ok<int> r) => r.value, 'value', expected));
}

void _expectErr(Result<int> res, String judul, String pesan) {
  expect(
    res,
    isA<Err<int>>()
        .having((Err<int> r) => r.judul, 'judul', judul)
        .having((Err<int> r) => r.pesan, 'pesan', pesan),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('BankService', () {
    late AppDatabase db;
    late BankService svc;

    setUp(() {
      db = AppDatabase.memory();
      svc = BankService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('processes all 5 bank types with running balance', () async {
      final tgl = DateTime(2026, 12, 6);

      _expectOk(
        await svc.simpan(kode: 'SETORAN', jumlah: 100000, tanggal: tgl),
        100000,
      );
      _expectOk(
        await svc.simpan(kode: 'BUNGA BANK', jumlah: 5000, tanggal: tgl),
        105000,
      );
      _expectOk(
        await svc.simpan(kode: 'PENARIKAN', jumlah: 30000, tanggal: tgl),
        75000,
      );
      _expectOk(
        await svc.simpan(kode: 'ADM BANK', jumlah: 2500, tanggal: tgl),
        72500,
      );
      _expectOk(
        await svc.simpan(kode: 'KOREKSI', jumlah: -12500, tanggal: tgl),
        60000,
      );

      final rows = await db.bankDao.getAll();
      expect(rows.length, 5);
      expect(rows.map((BankRow r) => r.no).toList(), <int>[1, 2, 3, 4, 5]);
      expect(rows.map((BankRow r) => r.kode).toList(), <String>[
        'SETORAN',
        'BUNGA BANK',
        'PENARIKAN',
        'ADM BANK',
        'KOREKSI',
      ]);
      expect(rows[0].setor, 100000);
      expect(rows[1].setor, 5000);
      expect(rows[2].ambil, 30000);
      expect(rows[3].ambil, 2500);
      expect(rows[4].setor, -12500);
      expect(rows[4].saldo, 60000);
    });

    test(
      'rejects PENARIKAN/ADM BANK exceeding balance and zero amount',
      () async {
        final tgl = DateTime(2026, 12, 6);
        await svc.simpan(kode: 'SETORAN', jumlah: 20000, tanggal: tgl);

        _expectErr(
          await svc.simpan(kode: 'PENARIKAN', jumlah: 25000, tanggal: tgl),
          'ERROR',
          'Saldo bank tidak cukup!',
        );
        _expectErr(
          await svc.simpan(kode: 'ADM BANK', jumlah: 25000, tanggal: tgl),
          'ERROR',
          'Saldo bank tidak cukup!',
        );
        _expectErr(
          await svc.simpan(kode: 'SETORAN', jumlah: 0, tanggal: tgl),
          'ERROR',
          'Jumlah belum di isi!',
        );
        expect((await db.bankDao.last())?.saldo, 20000);
      },
    );
  });

  testWidgets('BankScreen saves SETORAN, shows KOREKSI info & SALDO AKHIR', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(450, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = AppDatabase.memory();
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
          home: const BankScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byType(TextField), '75000');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Sukses'), findsOneWidget);
    expect(find.text('Transaksi telah tersimpan!'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('SALDO AKHIR'), findsOneWidget);
    expect(find.text('75.000'), findsWidgets);

    // Select KOREKSI -> shows exact info dialog
    await tester.tap(find.text('SETORAN').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('KOREKSI').last);
    await tester.pumpAndSettle();

    expect(find.text('Koreksi'), findsOneWidget);
    expect(
      find.text('Untuk mengurangi transaksi gunakan tanda Negatif (-)'),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  });
}
