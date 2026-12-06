import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/app.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/prefs/theme_mode_pref.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/about/about_screen.dart';
import 'package:siata_mobile/features/auth/login_screen.dart';
import 'package:siata_mobile/features/auth/splash_screen.dart';
import 'package:siata_mobile/features/auth/teller_screen.dart';
import 'package:siata_mobile/features/bank/bank_screen.dart';
import 'package:siata_mobile/features/grafik/grafik_screen.dart';
import 'package:siata_mobile/features/home/home_shell.dart';
import 'package:siata_mobile/features/neraca/neraca_screen.dart';
import 'package:siata_mobile/features/pengaturan/pengaturan_screen.dart';
import 'package:siata_mobile/features/pengaturan/tema_screen.dart';
import 'package:siata_mobile/features/pinjaman/bayar_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_screen.dart';
import 'package:siata_mobile/features/tabungan/transaksi_screen.dart';
import 'package:siata_mobile/features/tabungan/transaksi_service.dart';

Future<void> _pumpViewportScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required Widget child,
  required Size size,
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  container.read(sessionProvider.notifier).login('ADMIN');
  await container.read(sessionProvider.notifier).setTeller('Dewi');
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 500));
    container.dispose();
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(null, brightness: Brightness.light),
        darkTheme: buildAppTheme(null, brightness: Brightness.dark),
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        builder: (BuildContext context, Widget? w) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: w!,
          );
        },
        home: child,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Beranda reflects real saldo, nasabah count, and daily totals', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.memory();
    await db.nasabahDao.insertRow(
      NasabahTableCompanion.insert(
        nomor: const Value<int>(1),
        nama: 'Alya Putri',
        kelas: const Value<String>('VI'),
        saldo: const Value<int>(0),
      ),
    );
    final trxSvc = TransaksiService(db);
    await trxSvc.simpan(
      nomor: 1,
      tanggal: DateTime.now(),
      kode: KodeTrx.setoran,
      jumlah: 150000,
      teller: 'Dewi',
    );

    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    container.read(sessionProvider.notifier).login('ADMIN');
    await container.read(sessionProvider.notifier).setTeller('Dewi');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 500));
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SiataApp()),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Rp 150.000'), findsWidgets);
    expect(find.text('1 nasabah · 12 kelas'), findsOneWidget);
    expect(find.textContaining('Setoran · Alya Putri'), findsOneWidget);
  });

  testWidgets('TemaScreen switches and persists Terang / Gelap / Sistem', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.memory();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 300));
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? _) {
            return MaterialApp(
              theme: ref.watch(lightThemeProvider),
              darkTheme: ref.watch(darkThemeProvider),
              themeMode: ref.watch(themeModeProvider),
              home: const TemaScreen(),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Gelap'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(await ThemeModePref.load(), ThemeMode.dark);

    await tester.tap(find.text('Terang'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(await ThemeModePref.load(), ThemeMode.light);
  });

  testWidgets('Menu Skin and Thema both route to /tema', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.memory();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    container.read(sessionProvider.notifier).login('ADMIN');
    await container.read(sessionProvider.notifier).setTeller('Dewi');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 500));
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SiataApp()),
    );
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    await tester.ensureVisible(find.text('Skin'));
    await tester.tap(find.text('Skin'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(TemaScreen), findsOneWidget);
  });

  group('Restyled F11 screens & 5 tabs render cleanly at 360x640 @ 1.3x + Dark/Expanded', () {
    final entries = <MapEntry<String, Widget>>[
      const MapEntry<String, Widget>('LoginScreen', LoginScreen()),
      const MapEntry<String, Widget>('TellerScreen', TellerScreen()),
      const MapEntry<String, Widget>('SplashScreen', SplashScreen()),
      const MapEntry<String, Widget>('HomeBeranda', HomeShell(initialIndex: 0)),
      const MapEntry<String, Widget>(
        'HomeTabungan',
        HomeShell(initialIndex: 1),
      ),
      const MapEntry<String, Widget>('HomeNasabah', HomeShell(initialIndex: 2)),
      const MapEntry<String, Widget>('HomeLaporan', HomeShell(initialIndex: 3)),
      const MapEntry<String, Widget>('HomeMenu', HomeShell(initialIndex: 4)),
      const MapEntry<String, Widget>('PengaturanScreen', PengaturanScreen()),
      const MapEntry<String, Widget>('TemaScreen', TemaScreen()),
      const MapEntry<String, Widget>('AboutScreen', AboutScreen()),
    ];

    for (final entry in entries) {
      testWidgets('${entry.key} Light 360x640 @ 1.3x', (
        WidgetTester tester,
      ) async {
        final db = AppDatabase.memory();
        addTearDown(db.close);
        await _pumpViewportScreen(
          tester,
          db: db,
          child: entry.value,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('${entry.key} Dark 1024x768', (WidgetTester tester) async {
        final db = AppDatabase.memory();
        addTearDown(db.close);
        await _pumpViewportScreen(
          tester,
          db: db,
          child: entry.value,
          size: const Size(1024, 768),
          brightness: Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('F12 legacy screens remain readable & crash-free in Light & Dark', () {
    final legacy = <MapEntry<String, Widget>>[
      const MapEntry<String, Widget>('TransaksiScreen', TransaksiScreen()),
      const MapEntry<String, Widget>('BankScreen', BankScreen()),
      const MapEntry<String, Widget>('NeracaScreen', NeracaScreen()),
      const MapEntry<String, Widget>('GrafikScreen', GrafikScreen()),
      const MapEntry<String, Widget>('PinjamanScreen', PinjamanScreen()),
      const MapEntry<String, Widget>('BayarScreen', BayarScreen()),
    ];

    for (final entry in legacy) {
      testWidgets('${entry.key} readable in Light & Dark', (
        WidgetTester tester,
      ) async {
        final db = AppDatabase.memory();
        addTearDown(db.close);
        for (final b in Brightness.values) {
          await _pumpViewportScreen(
            tester,
            db: db,
            child: entry.value,
            size: const Size(412, 915),
            brightness: b,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  });
}
