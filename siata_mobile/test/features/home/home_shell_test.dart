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
  test('menu has exactly 23 buttons', () {
    final n = menuTabs.fold<int>(
      0,
      (a, t) => a + t.categories.fold<int>(0, (b, c) => b + c.items.length),
    );
    expect(n, 23);
  });

  testWidgets('every tab shows its buttons with exact labels', (tester) async {
    await _pumpHome(tester);
    expect(find.text('SIATA [SIATA Garuda]'), findsOneWidget);
    for (final tab in menuTabs) {
      await tester.tap(find.widgetWithText(Tab, tab.title));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      for (final cat in tab.categories) {
        expect(find.text(cat.title), findsWidgets, reason: cat.title);
        for (final item in cat.items) {
          expect(find.text(item.label), findsWidgets, reason: item.label);
        }
      }
    }
  });

  testWidgets('long press shows exact tooltip', (tester) async {
    await _pumpHome(tester);
    await tester.longPress(find.text('Nasabah'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tambah Nasabah & Kelas'), findsOneWidget);
  });

  testWidgets('last tab is remembered', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.widgetWithText(Tab, 'Tools'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('MENU'), 3);
  });

  testWidgets('stored tab index is restored', (tester) async {
    await _pumpHome(tester, prefs: <String, Object>{'MENU': 3});
    expect(find.text('Master Buku'), findsOneWidget);
  });

  testWidgets('calculator opens and computes', (tester) async {
    await _pumpHome(tester, prefs: <String, Object>{'MENU': 3});
    await tester.tap(find.text('Calculator'));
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
