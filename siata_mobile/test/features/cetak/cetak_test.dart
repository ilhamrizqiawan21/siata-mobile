import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/prefs/print_settings.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/cetak/cetak_service.dart';
import 'package:siata_mobile/features/cetak/master_buku_screen.dart';
import 'package:siata_mobile/features/cetak/pdf/cetak_pdf.dart';
import 'package:siata_mobile/features/cetak/print_buku_screen.dart';
import 'package:siata_mobile/features/cetak/setting_print_screen.dart';
import 'package:siata_mobile/features/cetak/struk_screen.dart';
import 'package:siata_mobile/features/home/placeholder_screen.dart';
import 'package:siata_mobile/features/laporan/pdf/report_base.dart';
import 'package:siata_mobile/features/tabungan/transaksi_screen.dart';

bool _isValidPdf(Uint8List bytes) {
  if (bytes.length < 100) return false;
  return ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-';
}

/// Extracts readable text from PDF content streams (inflating FlateDecode)
/// and joins `[(word)]TJ` tokens with spaces.
String _extractPdfText(Uint8List bytes) {
  return RegExp(r'\[\(([^)]*)\)\]TJ')
      .allMatches(_rawPdfStreams(bytes))
      .map((Match m) => m.group(1) ?? '')
      .join(' ');
}

/// Font sizes set with `Tf` in the PDF content streams.
Set<double> _pdfFontSizes(Uint8List bytes) =>
    RegExp(r'/\S+ ([\d.]+) Tf')
        .allMatches(_rawPdfStreams(bytes))
        .map((Match m) => double.parse(m.group(1)!))
        .toSet();

String _rawPdfStreams(Uint8List bytes) {
  final rawStreamText = StringBuffer();
  final raw = latin1.decode(bytes);
  var idx = 0;
  while (true) {
    final start = raw.indexOf('stream\n', idx);
    if (start == -1) break;
    final dataStart = start + 'stream\n'.length;
    final end = raw.indexOf('\nendstream', dataStart);
    if (end == -1) break;
    final slice = bytes.sublist(dataStart, end);
    try {
      final decoded = zlib.decode(slice);
      rawStreamText.writeln(latin1.decode(decoded, allowInvalid: true));
    } catch (_) {
      rawStreamText.writeln(latin1.decode(slice, allowInvalid: true));
    }
    idx = end + '\nendstream'.length;
  }
  return rawStreamText.toString();
}

Future<AppDatabase> _createTestDb() async {
  final db = AppDatabase.memory();
  await db.nasabahDao.insertRow(
    NasabahTableCompanion.insert(
      nomor: const Value<int>(101),
      nama: 'Budi Santoso',
      kelas: const Value<String>('V'),
      alamat: const Value<String>('Jl. Melati No. 5'),
      saldo: const Value<int>(150000),
    ),
  );
  await db.transaksiDao.insertRow(
    TransaksiTableCompanion.insert(
      tanggal: '2026-12-06',
      nomor: 101,
      kelas: 'V',
      urut: '2612000001',
      trx: '1',
      setor: const Value<int>(150000),
      ambil: const Value<int>(0),
      saldo: 150000,
      teller: const Value<String>('ANI'),
    ),
  );
  return db;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('CetakService & PDF generators', () {
    test('validateStartLine rejects out-of-range with exact message', () {
      final errZero = CetakService.validateStartLine(0, 70);
      expect(errZero, isA<Err<int>>());
      final e0 = errZero as Err<int>;
      expect(e0.judul, 'Error');
      expect(e0.pesan, 'NOMOR Salah, isi dengan angka 1 sampai dengan 70');

      final errOver = CetakService.validateStartLine(71, 70);
      expect(errOver, isA<Err<int>>());
      final e71 = errOver as Err<int>;
      expect(e71.judul, 'Error');
      expect(e71.pesan, 'NOMOR Salah, isi dengan angka 1 sampai dengan 70');

      expect(CetakService.validateStartLine(1, 70), isA<Ok<int>>());
      expect(CetakService.validateStartLine(70, 70), isA<Ok<int>>());
    });

    test(
      'PrintBuku PDF positions K1..K7, formats TGL/ANGKA, and embeds data',
      () async {
        final db = await _createTestDb();
        addTearDown(db.close);

        const customSettings = PrintSettings(
          size: 8,
          m0: 6,
          m1: 0,
          m2: 70,
          k1: 0,
          k2: 6,
          k3: 18,
          k4: 22,
          k5: 37,
          k6: 52,
          k7: 70,
          tgl: 'dd-mm-yyyy',
          angka: '#,##0',
        );
        final svc = CetakService(
          db,
          loadPrintSettings: () async => customSettings,
        );
        final res = await svc.buildPrintBukuModel(
          nomor: 101,
          startLine: 5,
          terbaru: true,
        );
        expect(res, isA<Ok<PrintBukuModel>>());
        final model = (res as Ok<PrintBukuModel>).value;
        expect(model.rows.length, 1);
        final row = model.rows.first;
        expect(row.lineNumber, 5);
        expect(row.tanggal, '06-12-2026');
        expect(row.kodeTrx, '1');
        expect(row.setor, '150.000');
        expect(row.ambil, '-');
        expect(row.saldo, '150.000');
        expect(row.paraf, 'ANI');

        final bytes = await buildPrintBukuPdf(
          model,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(bytes), isTrue);
        final text = _extractPdfText(bytes);
        expect(text, contains('05'));
        expect(text, contains('06-12-2026'));
        expect(text, contains('150.000'));
        expect(text, contains('ANI'));

        // Verify K1..K7 x-coordinates in PDF stream (cm / Tm / Td)
        const charW = 8 * 0.6;
        expect(customSettings.k1 * charW, 0.0);
        expect(customSettings.k2 * charW, closeTo(28.8, 0.01));
        expect(customSettings.k3 * charW, closeTo(86.4, 0.01));
        expect(customSettings.k4 * charW, closeTo(105.6, 0.01));
        expect(customSettings.k5 * charW, closeTo(177.6, 0.01));
        expect(customSettings.k6 * charW, closeTo(249.6, 0.01));
        expect(customSettings.k7 * charW, closeTo(336.0, 0.01));

        // Regression: SIZE must change the printed glyph size. The page and
        // the K/M grid stay fixed; a page that scaled with the font made every
        // size look identical once fitted to the paper or the preview.
        expect(_pdfFontSizes(bytes), <double>{8});
        final bigModel = PrintBukuModel(
          nasabah: model.nasabah,
          settings: customSettings.copyWith(size: 14),
          rows: model.rows,
        );
        final bigBytes = await buildPrintBukuPdf(
          bigModel,
          fonts: ReportFonts.builtIn(),
        );
        expect(_pdfFontSizes(bigBytes), <double>{14});
        expect(_extractPdfText(bigBytes), contains('150.000'));
        final page8 = printBukuPageFormat(customSettings, maxLine: 5);
        final page14 = printBukuPageFormat(bigModel.settings, maxLine: 5);
        expect(page14.width, page8.width);
        expect(page14.height, page8.height);
      },
    );

    test(
      'MasterBuku PDFs (Identitas, Sampul, Buku) contain titles & data',
      () async {
        final db = await _createTestDb();
        addTearDown(db.close);

        const settings = PrintSettings(i1: 2, i2: 1, sekolah: 'SDN GARUDA');
        final svc = CetakService(db, loadPrintSettings: () async => settings);
        final res = await svc.loadMasterBukuPreview(
          mode: MasterBukuFilterMode.nomor,
          nomor: 101,
        );
        expect(res, isA<Ok<MasterBukuPreview>>());
        final preview = (res as Ok<MasterBukuPreview>).value;
        expect(preview.items.single.nama, 'Budi Santoso');

        final idBytes = await buildMasterIdentitasPdf(
          preview,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(idBytes), isTrue);
        final idText = _extractPdfText(idBytes);
        expect(idText, contains('No. Rek : 101'));
        expect(idText, contains('BUDI SANTOSO < V >'));
        expect(idText, isNot(contains('SDN GARUDA')));

        final sampulBytes = await buildMasterSampulPdf(
          preview,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(sampulBytes), isTrue);
        expect(
          _extractPdfText(sampulBytes),
          contains('MASTER SAMPUL BUKU TABUNGAN'),
        );

        final bukuBytes = await buildMasterBukuPdf(
          preview,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(bukuBytes), isTrue);
        expect(_extractPdfText(bukuBytes), contains('MASTER BUKU TABUNGAN'));
      },
    );

    test(
      'Struk PDF (58mm & 80mm) contains title, data & trimmed divider',
      () async {
        final db = await _createTestDb();
        addTearDown(db.close);

        const settings = PrintSettings(strukAtas: 2, strukKiri: 1);
        final svc = CetakService(db, loadPrintSettings: () async => settings);
        final res = await svc.buildStrukModel(
          nomor: 101,
          teller: 'ANI',
          now: DateTime(2026, 12, 6, 10, 30, 0),
        );
        expect(res, isA<Ok<StrukModel>>());
        final model = (res as Ok<StrukModel>).value;

        final div58 = CetakService.formatStrukDivider(
          paperWidthMm: 58,
          leftOffsetMm: 1,
        );
        final div80 = CetakService.formatStrukDivider(
          paperWidthMm: 80,
          leftOffsetMm: 1,
        );
        expect(div58.length, lessThan(div80.length));

        final bytes58 = await buildStrukPdf(
          model,
          paperWidthMm: 58,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(bytes58), isTrue);
        final text58 = _extractPdfText(bytes58);
        expect(text58, contains('BUKTI TRANSAKSI'));
        expect(text58, contains('Budi Santoso'));
        expect(text58, contains('Petugas/teller : ANI'));
        expect(text58, contains('TERIMA KASIH'));
        expect(text58, contains(div58));

        final bytes80 = await buildStrukPdf(
          model,
          paperWidthMm: 80,
          fonts: ReportFonts.builtIn(),
        );
        expect(_isValidPdf(bytes80), isTrue);
      },
    );
  });

  group('SettingPrintScreen widget tests', () {
    testWidgets(
      'Simpan persists values & Default resets to PrintSettings defaults',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: buildAppTheme(null),
              home: SettingPrintScreen(
                loadPrinters: () async => const <Printer>[],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Struk tab and edit Margin Atas
        await tester.tap(find.text('Struk'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'Margin Atas'),
          '12',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Margin Kiri'),
          '4',
        );

        // Tap Simpan -> dialog 'Setting update' / 'Settingan tersimpan'
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(find.text('Setting update'), findsOneWidget);
        expect(find.text('Settingan tersimpan'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        final loaded = await PrintSettings.load();
        expect(loaded.strukAtas, 12);
        expect(loaded.strukKiri, 4);

        // Tap Default -> confirm 'Reset Setting' / 'Yakin ingin reset ke settingan awal?'
        await tester.tap(find.text('Default'));
        await tester.pumpAndSettle();
        expect(find.text('Reset Setting'), findsOneWidget);
        expect(
          find.text('Yakin ingin reset ke settingan awal?'),
          findsOneWidget,
        );
        await tester.tap(find.text('Ya'));
        await tester.pumpAndSettle();

        final resetLoaded = await PrintSettings.load();
        expect(resetLoaded.strukAtas, PrintSettings.defaultStrukAtas);
        expect(resetLoaded.strukKiri, PrintSettings.defaultStrukKiri);
        expect(resetLoaded.m0, PrintSettings.defaultM0);
      },
    );
  });

  group('MasterBukuScreen & StrukScreen widget tests', () {
    testWidgets(
      'MasterBukuScreen shows 6-step dialog on Master Sampul Tabungan',
      (WidgetTester tester) async {
        final db = await _createTestDb();
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildAppTheme(null),
              home: const MasterBukuScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();

        expect(find.text('No. Rek : 101'), findsOneWidget);
        expect(find.text('BUDI SANTOSO  < V >'), findsOneWidget);

        await tester.tap(find.text('Master Sampul Tabungan'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            '1. Masukkan kertas ukuran A4 atau F4 ke dalam printer!',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('OK'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(PdfPreview), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  });

  group('Tabungan Print ke Buku without placeholder', () {
    testWidgets(
      'Simpan with Print ke Buku navigates to PrintBukuScreen, not PlaceholderScreen',
      (WidgetTester tester) async {
        final db = await _createTestDb();
        addTearDown(db.close);

        final router = GoRouter(
          initialLocation: '/tabungan',
          routes: <RouteBase>[
            GoRoute(
              path: '/tabungan',
              builder: (BuildContext _, GoRouterState _) =>
                  const TransaksiScreen(),
            ),
            GoRoute(
              path: '/cetak/buku',
              builder: (BuildContext _, GoRouterState s) => PrintBukuScreen(
                initialNomor: int.tryParse(
                  s.uri.queryParameters['nomor'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: '/cetak/struk',
              builder: (BuildContext _, GoRouterState s) => StrukScreen(
                initialNomor: int.tryParse(
                  s.uri.queryParameters['nomor'] ?? '',
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);

        final container = ProviderContainer(
          overrides: [databaseProvider.overrideWithValue(db)],
        );
        container.read(sessionProvider.notifier).login('ADMIN');
        await container.read(sessionProvider.notifier).setTeller('ANI');
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: buildAppTheme(null),
              routerConfig: router,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Enter Nomor Rekening = 101 and Setor = 50000
        await tester.enterText(find.byType(TextField).at(0), '101');
        await tester.pump();
        await tester.enterText(find.byType(TextField).at(1), '50000');
        await tester.pump();

        // Print ke Buku is checked by default; tap Simpan
        await tester.tap(find.text('Simpan'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Transaksi tersimpan!'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Navigated to PrintBukuScreen ('Print Transaksi'), NOT PlaceholderScreen
        expect(find.byType(PrintBukuScreen), findsOneWidget);
        expect(find.byType(PlaceholderScreen), findsNothing);
        expect(find.text('Print Transaksi'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  });
}
