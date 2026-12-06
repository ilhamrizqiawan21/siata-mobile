import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/core/router.dart';
import 'package:siata_mobile/core/session.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/core/theme/aura_themes.dart';
import 'package:siata_mobile/features/about/about_screen.dart';
import 'package:siata_mobile/features/auth/auth_service.dart';
import 'package:siata_mobile/features/backup/backup_screen.dart';
import 'package:siata_mobile/features/bank/bank_screen.dart';
import 'package:siata_mobile/features/bank/bank_service.dart';
import 'package:siata_mobile/features/cetak/setting_print_screen.dart';
import 'package:siata_mobile/features/home/exit_screen.dart';
import 'package:siata_mobile/features/home/home_shell.dart';
import 'package:siata_mobile/features/home/placeholder_screen.dart';
import 'package:siata_mobile/features/nasabah/nasabah_screen.dart';
import 'package:siata_mobile/features/nasabah/nasabah_service.dart';
import 'package:siata_mobile/features/neraca/neraca_screen.dart';
import 'package:siata_mobile/features/neraca/neraca_service.dart';
import 'package:siata_mobile/features/pengaturan/pengaturan_screen.dart';
import 'package:siata_mobile/features/pengaturan/pengaturan_service.dart';
import 'package:siata_mobile/features/pengaturan/tema_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_service.dart';
import 'package:siata_mobile/features/tabungan/transaksi_screen.dart';
import 'package:siata_mobile/features/tabungan/transaksi_service.dart';

Future<void> _pumpWithViewport(
  WidgetTester tester, {
  required AppDatabase db,
  required Size size,
  required Widget child,
  double textScale = 1.0,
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
    await tester.pump(const Duration(milliseconds: 500));
    container.dispose();
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(null),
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

  group('PengaturanService & About/Tema/Pengaturan checks', () {
    test('changePassword validation & success + invalid logo guard', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final svc = PengaturanService(
        db,
        decodeImage: (Uint8List b) async => b.length > 4,
      );

      final empty = await svc.changePassword(
        username: 'ADMIN',
        oldPassword: '',
        newPassword: '123',
        repeatPassword: '123',
      );
      expect(empty, isA<Err<void>>());
      expect((empty as Err<void>).judul, 'Password di isi');
      expect(empty.pesan, 'Maaf Password harus di isi');

      final mismatch = await svc.changePassword(
        username: 'ADMIN',
        oldPassword: 'admin',
        newPassword: '123',
        repeatPassword: '456',
      );
      expect(mismatch, isA<Err<void>>());
      expect((mismatch as Err<void>).judul, 'GAGAL');
      expect(
        mismatch.pesan,
        'Password baru tidak sama dengan ulang password baru!',
      );

      final wrongOld = await svc.changePassword(
        username: 'ADMIN',
        oldPassword: 'salah',
        newPassword: 'baru',
        repeatPassword: 'baru',
      );
      expect(wrongOld, isA<Err<void>>());
      expect((wrongOld as Err<void>).judul, 'GAGAL');
      expect(wrongOld.pesan, 'Password lama salah!');

      final ok = await svc.changePassword(
        username: 'ADMIN',
        oldPassword: 'admin',
        newPassword: 'baru',
        repeatPassword: 'baru',
      );
      expect(ok, isA<Ok<void>>());

      // Verify AuthService accepts new password
      final auth = AuthService(db.settingDao);
      expect(await auth.login('admin', 'baru'), isA<Ok<String>>());

      // Invalid logo rejected with exact text
      final badLogo = await svc.saveLogoBytes(
        Uint8List.fromList(<int>[1, 2]),
        extension: '.jpg',
      );
      expect(badLogo, isA<Err<String>>());
      expect((badLogo as Err<String>).judul, 'Logo Gagal');
      expect(badLogo.pesan, 'Maaf file gambar tidak cocok!');
    });

    test('Garuda default + Aura-1..14 presets exist', () {
      expect(auraThemes.length, 14);
      for (var i = 1; i <= 14; i++) {
        expect(auraThemes[i - 1].name, 'Aura-$i');
      }
      expect(defaultSkin, 'Garuda');
    });
  });

  group('Checklist §14 consistency checks', () {
    test(
      'repairSaldo produces 0 changes and Neraca stays consistent',
      () async {
        final db = AppDatabase.memory();
        addTearDown(db.close);

        final nasabahSvc = NasabahService(db);
        final trxSvc = TransaksiService(db);
        final bankSvc = BankService(db);
        final pinjSvc = PinjamanService(db);
        final neracaSvc = NeracaService(db);

        await db.nasabahDao.insertRow(
          NasabahTableCompanion.insert(
            nomor: const Value<int>(1),
            nama: 'Siswa 1',
            kelas: const Value<String>('I'),
            saldo: const Value<int>(0),
          ),
        );
        await db.nasabahDao.insertRow(
          NasabahTableCompanion.insert(
            nomor: const Value<int>(2),
            nama: 'Siswa 2',
            kelas: const Value<String>('II'),
            saldo: const Value<int>(0),
          ),
        );

        final today = DateTime(2026, 12, 6);
        await trxSvc.simpan(
          nomor: 1,
          tanggal: today,
          kode: KodeTrx.setoran,
          jumlah: 100000,
          teller: 'ANI',
        );
        await trxSvc.simpan(
          nomor: 2,
          tanggal: today,
          kode: KodeTrx.setoran,
          jumlah: 200000,
          teller: 'ANI',
        );
        await trxSvc.simpan(
          nomor: 1,
          tanggal: today,
          kode: KodeTrx.penarikan,
          jumlah: 25000,
          teller: 'ANI',
        );

        await nasabahSvc.repairSaldo();
        expect((await db.nasabahDao.byId(1))?.saldo, 75000);
        expect((await db.nasabahDao.byId(2))?.saldo, 200000);

        // Bank = 175.000, Piutang = 100.000 -> Aset = 275.000 == Tabungan (75.000 + 200.000)
        await bankSvc.simpan(kode: 'SETORAN', jumlah: 175000, tanggal: today);
        await db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: const Value<int>(1),
            nama: 'Guru 1',
          ),
        );
        await pinjSvc.pinjam(kodePeminjam: 1, jumlah: 100000, tanggal: today);

        final neraca = await neracaSvc.load();
        expect(neraca.tabungan, 275000);
        expect(neraca.bank, 175000);
        expect(neraca.tunggakan, 100000);
        expect(neraca.aset, 275000);
        expect(neraca.status, NeracaStatus.aman);
      },
    );

    testWidgets('No routes in router resolve to PlaceholderScreen', (
      WidgetTester tester,
    ) async {
      final db = AppDatabase.memory();
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      container.read(sessionProvider.notifier).login('ADMIN');
      await container.read(sessionProvider.notifier).setTeller('ANI');
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 500));
        container.dispose();
      });

      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: buildAppTheme(null),
            routerConfig: router,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      for (final path in const <String>[
        '/home',
        '/pengaturan',
        '/tema',
        '/about',
        '/backup',
        '/exit',
      ]) {
        router.go(path);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.byType(PlaceholderScreen),
          findsNothing,
          reason: '$path should not render PlaceholderScreen',
        );
      }
      expect(find.text('About SIATA ver. 1.0.0'), findsOneWidget);
    });
  });

  group('Responsive & Accessibility QA (360x640 @ 1.3x and 800x1280)', () {
    final screens = <MapEntry<String, Widget>>[
      const MapEntry<String, Widget>('HomeShell', HomeShell()),
      const MapEntry<String, Widget>('TransaksiScreen', TransaksiScreen()),
      const MapEntry<String, Widget>('NasabahScreen', NasabahScreen()),
      const MapEntry<String, Widget>('BankScreen', BankScreen()),
      const MapEntry<String, Widget>('NeracaScreen', NeracaScreen()),
      const MapEntry<String, Widget>('PinjamanScreen', PinjamanScreen()),
      MapEntry<String, Widget>(
        'SettingPrintScreen',
        SettingPrintScreen(loadPrinters: () async => const []),
      ),
      const MapEntry<String, Widget>('PengaturanScreen', PengaturanScreen()),
      const MapEntry<String, Widget>('TemaScreen', TemaScreen()),
      const MapEntry<String, Widget>('AboutScreen', AboutScreen()),
      const MapEntry<String, Widget>('BackupScreen', BackupScreen()),
      const MapEntry<String, Widget>('ExitScreen', ExitScreen()),
    ];

    for (final entry in screens) {
      testWidgets('${entry.key} renders cleanly on 360x640 with 1.3x text', (
        WidgetTester tester,
      ) async {
        final db = AppDatabase.memory();
        addTearDown(db.close);

        await _pumpWithViewport(
          tester,
          db: db,
          size: const Size(360, 640),
          textScale: 1.3,
          child: entry.value,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('${entry.key} renders cleanly on 800x1280 tablet', (
        WidgetTester tester,
      ) async {
        final db = AppDatabase.memory();
        addTearDown(db.close);

        await _pumpWithViewport(
          tester,
          db: db,
          size: const Size(800, 1280),
          textScale: 1.0,
          child: entry.value,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
