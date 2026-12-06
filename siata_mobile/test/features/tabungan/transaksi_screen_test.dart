import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/tabungan/tampilan_panel.dart';
import 'package:siata_mobile/features/tabungan/transaksi_screen.dart';

Future<AppDatabase> _pumpTransaksi(
  WidgetTester tester, {
  Size size = const Size(800, 1400),
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = AppDatabase.memory();
  await db.nasabahDao.insertRow(
    NasabahTableCompanion.insert(
      nomor: const Value<int>(1),
      nama: 'Budi',
      kelas: const Value<String>('I'),
      saldo: const Value<int>(0),
    ),
  );
  await db.nasabahDao.insertRow(
    NasabahTableCompanion.insert(
      nomor: const Value<int>(2),
      nama: 'Sari',
      kelas: const Value<String>('II'),
      saldo: const Value<int>(50000),
    ),
  );

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  container.read(sessionProvider.notifier).login('ADMIN');
  await container.read(sessionProvider.notifier).setTeller('BUDI');
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(null),
        home: const TransaksiScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));

  // CHKPRINT starts checked like the original; uncheck it so Simpan stays on
  // this screen (no /cetak/buku route in this test harness).
  final chk = find.byType(Checkbox);
  expect(tester.widget<Checkbox>(chk).value, isTrue);
  await tester.tap(chk);
  await tester.pump();
  expect(tester.widget<Checkbox>(chk).value, isFalse);
  return db;
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('TransaksiScreen setoran, tarik seluruhnya, & koreksi hint', (
    tester,
  ) async {
    final db = await _pumpTransaksi(tester);

    expect(find.text('Silahkan Ketik Nomor Nasabah'), findsOneWidget);

    // Enter NOMOR = 1 -> displays Budi
    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.pump();
    expect(find.text('Budi (I)'), findsOneWidget);

    // Enter SETOR Rp = 100000 and tap Simpan
    await tester.enterText(find.byType(TextField).at(1), '100000');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Transaksi tersimpan!'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('SALDO AKHIR'), findsOneWidget);
    expect(find.text('100.000'), findsWidgets);
    expect((await db.nasabahDao.byId(1))?.saldo, 100000);

    // Switch to PENARIKAN and withdraw full balance -> confirm dialog
    await tester.tap(find.text('PENARIKAN'));
    await tester.pump();
    expect(find.text('AMBIL Rp'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tarik Seluruhnya?'), findsOneWidget);
    expect(
      find.text('Yakin ingin menarik tabungan seluruhnya?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ya'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Transaksi tersimpan!'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect((await db.nasabahDao.byId(1))?.saldo, 0);

    // Switch to KOREKSI and focus MoneyField -> shows PENTING once
    await tester.tap(find.text('KOREKSI'));
    await tester.pump();
    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('PENTING'), findsOneWidget);
    expect(
      find.text(
        'Untuk mengurangi saldo,\n gunakan tanda negatif (-). Contoh: -5000',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pump();
  });

  testWidgets('Transaksi Harian tab filters daily transactions and footers', (
    tester,
  ) async {
    await _pumpTransaksi(tester, size: const Size(400, 800));

    // Save setoran for nomor 1
    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), '25000');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('OK'));
    await tester.pump();

    // Save setoran for nomor 2
    await tester.enterText(find.byType(TextField).at(0), '2');
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), '40000');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('OK'));
    await tester.pump();

    // Switch to Transaksi Harian tab
    await tester.tap(find.text('Transaksi Harian'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('Sari'), findsOneWidget);
    expect(find.text('65.000'), findsOneWidget);

    // Filter by Nama = Sari
    await tester.tap(find.text('- Pilih Pencarian -'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Nama').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(find.byType(TextField).last, 'Sari');
    await tester.pump();

    expect(find.text('Sari'), findsWidgets);
    expect(find.text('Budi'), findsNothing);
    expect(find.text('40.000'), findsWidgets);
  });

  testWidgets('TampilanPanel opens and updates SETTING animasi & gramode', (
    tester,
  ) async {
    final db = await _pumpTransaksi(tester);

    await tester.tap(find.byIcon(Icons.palette));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(TampilanPanel), findsOneWidget);
    await tester.tap(find.text('Animasi 1'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('L2R'));
    await tester.pump(const Duration(milliseconds: 200));

    final settings = await db.settingDao.getAll();
    expect(settings.first.animasi, 1);
    expect(settings.first.graMode, 0);

    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TampilanPanel), findsNothing);
  });
}
