import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/app.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/features/home/calculator_model.dart';
import 'package:siata_mobile/features/home/home_menu.dart';

Future<ProviderContainer> _pumpHome(
  WidgetTester tester, {
  Map<String, Object> prefs = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  await initializeDateFormatting('id_ID');
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase.memory();
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  container.read(sessionProvider.notifier).login('ADMIN');
  await container.read(sessionProvider.notifier).setTeller('Ani');
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    container.dispose();
    await db.close();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const SiataApp()),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
  return container;
}

void main() {
  test('allLegacyMenuItems has all 23 legacy entries', () {
    expect(allLegacyMenuItems.length, 23);
  });

  testWidgets('bottom nav switches between all 5 tabs and Menu has 23 items', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    expect(find.text('SIATA Garuda'), findsOneWidget);
    expect(find.text('Teller: Ani'), findsOneWidget);
    expect(find.text('Total tabungan'), findsOneWidget);

    for (final tab in const <String>[
      'Beranda',
      'Tabungan',
      'Nasabah',
      'Laporan',
      'Menu',
    ]) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
        findsOneWidget,
      );
    }

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    for (final cat in menuCategories) {
      await tester.ensureVisible(find.text(cat.title).last);
      expect(find.text(cat.title), findsWidgets, reason: cat.title);
      for (final item in cat.items) {
        await tester.ensureVisible(find.text(item.label).last);
        expect(find.text(item.label), findsWidgets, reason: item.label);
      }
    }
  });

  testWidgets('last tab is remembered in SharedPreferences MENU key', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('MENU'), 4);
  });

  testWidgets('stored tab index is restored', (WidgetTester tester) async {
    await _pumpHome(tester, prefs: <String, Object>{'MENU': 4});
    expect(find.text('Master Buku'), findsOneWidget);
  });

  testWidgets('calculator opens from Menu and computes', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, prefs: <String, Object>{'MENU': 4});
    await tester.ensureVisible(find.text('Calculator').last);
    await tester.tap(find.text('Calculator').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (final k in <String>['2', '+', '3', '=']) {
      await tester.tap(find.text(k).last);
      await tester.pump();
    }
    expect(
      tester.widget<Text>(find.byKey(const Key('calc-display'))).data,
      '5',
    );
  });

  test('CalculatorModel arithmetic and divide by zero', () {
    final m = CalculatorModel()
      ..digit('9')
      ..operator('÷')
      ..digit('4')
      ..equals();
    expect(m.display, '2.25');
    m
      ..clear()
      ..digit('5')
      ..operator('÷')
      ..digit('0')
      ..equals();
    expect(m.display, 'Error');
  });
}
