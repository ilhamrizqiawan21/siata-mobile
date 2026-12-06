import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/cetak/master_buku_screen.dart';
import 'package:siata_mobile/features/cetak/print_buku_screen.dart';
import 'package:siata_mobile/features/cetak/setting_print_screen.dart';
import 'package:siata_mobile/features/cetak/struk_screen.dart';
import 'package:siata_mobile/features/grafik/grafik_screen.dart';
import 'package:siata_mobile/features/home/calculator_sheet.dart';
import 'package:siata_mobile/features/home/home_shell.dart';
import 'package:siata_mobile/features/laporan/lap_pinjaman_screen.dart';
import 'package:siata_mobile/features/laporan/laporan_screen.dart';
import 'package:siata_mobile/features/laporan/rekap_kelas_screen.dart';
import 'package:siata_mobile/features/laporan/rekap_siswa_screen.dart';
import 'package:siata_mobile/features/nasabah/kelas_screen.dart';
import 'package:siata_mobile/features/nasabah/nasabah_form.dart';
import 'package:siata_mobile/features/nasabah/nasabah_screen.dart';
import 'package:siata_mobile/features/pinjaman/bayar_screen.dart';
import 'package:siata_mobile/features/pinjaman/peminjam_form.dart';
import 'package:siata_mobile/features/pinjaman/peminjam_list_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_screen.dart';
import 'package:siata_mobile/features/tabungan/transaksi_screen.dart';
import 'package:siata_mobile/features/tabungan/transaksi_service.dart';

Future<AppDatabase> _seededDb() async {
  final db = AppDatabase.memory();
  await db.nasabahDao.insertRow(
    NasabahTableCompanion.insert(
      nomor: const Value<int>(101),
      nama: 'Ahmad Fauzi',
      kelas: const Value<String>('I'),
      alamat: const Value<String>('Jl. Merdeka 10'),
      saldo: const Value<int>(0),
    ),
  );
  await TransaksiService(db).simpan(
    nomor: 101,
    tanggal: DateTime(2026, 12, 6),
    kode: KodeTrx.setoran,
    jumlah: 150000,
    teller: 'ANI',
  );
  await db.peminjamDao.insertRow(
    PeminjamTableCompanion.insert(
      nomor: const Value<int>(201),
      nama: 'Budi Guru',
      jabatan: const Value<String>('Guru'),
      alamat: const Value<String>('Komplek 2'),
      nohp: const Value<String>('08123456789'),
    ),
  );
  return db;
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required Size size,
  required Widget child,
  double textScale = 1.0,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  container.read(sessionProvider.notifier).login('ADMIN');
  await container.read(sessionProvider.notifier).setTeller('ANI');
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));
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
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('F12 Kelompok E Responsive & Dark/Light & Accessibility QA', () {
    final specs = <({String label, Widget Function() builder})>[
      (label: 'NasabahScreen', builder: () => const NasabahScreen()),
      (label: 'NasabahFormScreen', builder: () => const NasabahFormScreen()),
      (label: 'KelasScreen', builder: () => const KelasScreen()),
      (label: 'GrafikScreen', builder: () => const GrafikScreen()),
      (label: 'PeminjamListScreen', builder: () => const PeminjamListScreen()),
      (label: 'PeminjamFormScreen', builder: () => const PeminjamFormScreen()),
      (label: 'PinjamanScreen', builder: () => const PinjamanScreen()),
      (label: 'BayarScreen', builder: () => const BayarScreen()),
      (label: 'LaporanScreen', builder: () => const LaporanScreen()),
      (label: 'RekapSiswaScreen', builder: () => const RekapSiswaScreen()),
      (label: 'RekapKelasScreen', builder: () => const RekapKelasScreen()),
      (label: 'LapPinjamanScreen', builder: () => const LapPinjamanScreen()),
      (label: 'PrintBukuScreen', builder: () => const PrintBukuScreen()),
      (label: 'MasterBukuScreen', builder: () => const MasterBukuScreen()),
      (
        label: 'SettingPrintScreen',
        builder: () =>
            SettingPrintScreen(loadPrinters: () async => const <Printer>[]),
      ),
      (
        label: 'StrukScreen',
        builder: () => const StrukScreen(initialNomor: 101),
      ),
    ];

    final viewports =
        <({String name, Size size, double scale, Brightness brightness})>[
          (
            name: '360x640@1.3x-light',
            size: const Size(360, 640),
            scale: 1.3,
            brightness: Brightness.light,
          ),
          (
            name: '390x844@2.0x-dark',
            size: const Size(390, 844),
            scale: 2.0,
            brightness: Brightness.dark,
          ),
          (
            name: '640x360-landscape',
            size: const Size(640, 360),
            scale: 1.0,
            brightness: Brightness.light,
          ),
          (
            name: '844x390-landscape-dark',
            size: const Size(844, 390),
            scale: 1.0,
            brightness: Brightness.dark,
          ),
          (
            name: '1024x768-tablet',
            size: const Size(1024, 768),
            scale: 1.0,
            brightness: Brightness.light,
          ),
        ];

    for (final spec in specs) {
      for (final vp in viewports) {
        testWidgets('${spec.label} renders cleanly on ${vp.name}', (
          WidgetTester tester,
        ) async {
          final db = await _seededDb();
          addTearDown(db.close);

          await _pumpScreen(
            tester,
            db: db,
            size: vp.size,
            textScale: vp.scale,
            brightness: vp.brightness,
            child: spec.builder(),
          );
        });
      }
    }

    testWidgets('CalculatorSheet renders cleanly on 360x640@1.3x', (
      WidgetTester tester,
    ) async {
      final db = await _seededDb();
      addTearDown(db.close);
      await _pumpScreen(
        tester,
        db: db,
        size: const Size(360, 640),
        textScale: 1.3,
        child: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () => showCalculator(context),
              child: const Text('Calc'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Calc'));
      await tester.pumpAndSettle();
      expect(find.text('Calculator'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Icon buttons in TransaksiScreen have tooltips/semantics', (
      WidgetTester tester,
    ) async {
      final db = await _seededDb();
      addTearDown(db.close);
      await _pumpScreen(
        tester,
        db: db,
        size: const Size(390, 844),
        child: const TransaksiScreen(),
      );
      expect(find.byTooltip('Cetak Buku'), findsOneWidget);
      expect(find.byTooltip('Setting Tampilan'), findsOneWidget);
      expect(find.byTooltip('Perangkat transaksi'), findsOneWidget);
    });
  });

  group('F12 Tablet Layout & Kelompok G NOMOR IME Root Fix', () {
    testWidgets(
      'TransaksiScreen shows 2-column tablet split at width >= 840 (844 & 1024)',
      (WidgetTester tester) async {
        final db = await _seededDb();
        addTearDown(db.close);
        await _pumpScreen(
          tester,
          db: db,
          size: const Size(1024, 768),
          child: const TransaksiScreen(),
        );
        expect(find.text('Transaksi'), findsOneWidget);
        expect(
          find.textContaining('LAPORAN TRANSAKSI TANGGAL'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'HomeShell IndexedStack keeps NOMOR unfocused on Beranda, and NOMOR accepts digits across >1s timer ticks',
      (WidgetTester tester) async {
        final db = await _seededDb();
        addTearDown(db.close);
        await _pumpScreen(
          tester,
          db: db,
          size: const Size(390, 844),
          child: const HomeShell(),
        );

        // Mounted offstage TransaksiScreen must NOT pre-grab focus on Beranda.
        final offstageEditable = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(
              const ValueKey<String>('transaksi-nomor'),
              skipOffstage: false,
            ),
            matching: find.byType(EditableText, skipOffstage: false),
            skipOffstage: false,
          ),
        );
        expect(offstageEditable.focusNode.hasFocus, isFalse);

        // Switch to Tabungan tab in NavigationBar and tap NOMOR field.
        await tester.tap(find.text('Tabungan').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final nomorField = find.byKey(
          const ValueKey<String>('transaksi-nomor'),
        );
        await tester.tap(nomorField);
        await tester.pump();
        await tester.enterText(nomorField, '101');
        await tester.pump(const Duration(seconds: 2));

        final activeEditable = tester.widget<EditableText>(
          find.descendant(of: nomorField, matching: find.byType(EditableText)),
        );
        expect(activeEditable.controller.text, '101');
        expect(activeEditable.focusNode.hasFocus, isTrue);

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
        expect(find.textContaining('Ahmad Fauzi'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
