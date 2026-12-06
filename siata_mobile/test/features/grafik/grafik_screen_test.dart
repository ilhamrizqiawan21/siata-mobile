import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/grafik/grafik_screen.dart';

void main() {
  testWidgets(
    'GrafikScreen toggles Tampilkan Nama / Sembunyikan Nama & scrolls >10',
    (tester) async {
      tester.view.physicalSize = const Size(500, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = AppDatabase.memory();
      for (var i = 1; i <= 12; i++) {
        await db.nasabahDao.insertRow(
          NasabahTableCompanion.insert(
            nomor: Value<int>(i),
            nama: 'Siswa$i',
            saldo: Value<int>(i * 10000),
          ),
        );
      }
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
            home: const GrafikScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Grafik Saldo Nasabah'), findsOneWidget);
      expect(find.text('Tampilkan Nama'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('1. Siswa1'), findsNothing);
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      await tester.tap(find.text('Tampilkan Nama'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Sembunyikan Nama'), findsOneWidget);
      expect(find.text('1. Siswa1'), findsOneWidget);

      await tester.tap(find.text('Sembunyikan Nama'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Tampilkan Nama'), findsOneWidget);
      expect(find.text('1. Siswa1'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
