import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/app.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/features/home/home_shell.dart';

Future<AppDatabase> _pumpApp(WidgetTester tester) async {
  await initializeDateFormatting('id_ID');
  final db = AppDatabase.memory();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const SiataApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return db;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('redirects to login when not logged in', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(HomeShell), findsNothing);
  });

  testWidgets('wrong password shows error', (tester) async {
    await _pumpApp(tester);
    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'x');
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Maaf, Password anda salah!'), findsOneWidget);
  });

  testWidgets('login -> teller -> splash -> home', (tester) async {
    await _pumpApp(tester);
    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'admin');
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Nama Teller/Petugas'), findsOneWidget);

    // Empty teller name -> error
    await tester.tap(find.text('O K'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Nama Teller wajib di isi'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), 'Ani');
    await tester.tap(find.text('O K'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(HomeShell), findsNothing); // splash
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Teller: ANI'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('LAST_TELLER'), 'ANI');
  });
}
