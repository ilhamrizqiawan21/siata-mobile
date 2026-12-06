import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/pinjaman/bayar_screen.dart';
import 'package:siata_mobile/features/pinjaman/peminjam_form.dart';
import 'package:siata_mobile/features/pinjaman/peminjam_list_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_screen.dart';
import 'package:siata_mobile/features/pinjaman/pinjaman_service.dart';

void _expectOk<T>(Result<T> res, T expected) {
  expect(res, isA<Ok<T>>().having((Ok<T> r) => r.value, 'value', expected));
}

void _expectErr<T>(Result<T> res, String judul, String pesanPrefix) {
  expect(
    res,
    isA<Err<T>>()
        .having((Err<T> r) => r.judul, 'judul', judul)
        .having((Err<T> r) => r.pesan, 'pesan', startsWith(pesanPrefix)),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('PeminjamService & PinjamanService', () {
    late AppDatabase db;
    late PeminjamService peminjamSvc;
    late PinjamanService pinjamanSvc;

    setUp(() {
      db = AppDatabase.memory();
      peminjamSvc = PeminjamService(db);
      pinjamanSvc = PinjamanService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('pinjam 1.000.000 -> bayar 400.000 -> bayar 600.000 (LUNAS), sequential P-/B-, & delete guard', () async {
      final tgl = DateTime(2026, 12, 6);

      // Validation checks for Peminjam
      _expectErr(
        await peminjamSvc.tambah(
          nomor: 1,
          nama: '   ',
          jabatan: 'Guru',
          alamat: 'Jl. A',
          nohp: '081',
        ),
        'Error',
        'Maaf Nama harus di isi!',
      );
      _expectErr(
        await peminjamSvc.tambah(
          nomor: null,
          nama: 'Budi',
          jabatan: 'Guru',
          alamat: 'Jl. A',
          nohp: '081',
        ),
        'SIATA',
        'Maaf NOMOR harus di isi!',
      );

      expect(await peminjamSvc.nextNomor(), 1);
      expect(
        await peminjamSvc.tambah(
          nomor: 1,
          nama: 'Budi',
          jabatan: 'Guru',
          alamat: 'Jl. Mawar',
          nohp: '08123',
        ),
        isA<Ok<void>>(),
      );
      _expectErr(
        await peminjamSvc.tambah(
          nomor: 1,
          nama: 'Dup',
          jabatan: '',
          alamat: '',
          nohp: '',
        ),
        'NOMOR SALAH',
        'MAAF, Nomor 1 Sudah digunakan!',
      );

      // Borrow 1.000.000 -> P-001
      _expectOk(
        await pinjamanSvc.pinjam(
          kodePeminjam: 1,
          jumlah: 1000000,
          tanggal: tgl,
        ),
        'P-001',
      );
      var peminjam = (await db.peminjamDao.byId(1))!;
      expect(peminjam.total, 1000000);
      expect(peminjam.bayar, 0);
      expect(peminjam.sisa, 1000000);

      // Second loan check to verify P-002 sequential numbering
      _expectOk(
        await pinjamanSvc.pinjam(kodePeminjam: 1, jumlah: 500000, tanggal: tgl),
        'P-002',
      );
      peminjam = (await db.peminjamDao.byId(1))!;
      expect(peminjam.total, 1500000);
      expect(peminjam.sisa, 1500000);

      // Pay 400.000 on P-001 -> B-001, sisa 600.000 BELUM LUNAS
      final b1 = await pinjamanSvc.bayar(
        noPinjam: 'P-001',
        bayar: 400000,
        tanggal: tgl,
      );
      expect(
        b1,
        isA<Ok<BayarOutcome>>()
            .having((Ok<BayarOutcome> r) => r.value.noBayar, 'no', 'B-001')
            .having((Ok<BayarOutcome> r) => r.value.sisaBaru, 'sisa', 600000)
            .having(
              (Ok<BayarOutcome> r) => r.value.keterangan,
              'ket',
              'BELUM LUNAS',
            ),
      );

      // Attempt to pay > sisa (700.000 > 600.000) -> rejected
      _expectErr(
        await pinjamanSvc.bayar(noPinjam: 'P-001', bayar: 700000, tanggal: tgl),
        'ERROR',
        'Jumlah Bayar tidak boleh lebih besar dari Sisa Pinjaman',
      );

      // Delete borrower while SISA > 0 -> rejected
      _expectErr(
        await peminjamSvc.hapus(1),
        'GAGAL',
        'Maaf Budi ,tidak bisa dihapus. Sisa pinjaman yang harus dilunasi Rp 1.100.000',
      );

      // Pay off P-001 (600.000) -> B-002 LUNAS
      final b2 = await pinjamanSvc.bayar(
        noPinjam: 'P-001',
        bayar: 600000,
        tanggal: tgl,
      );
      expect(
        b2,
        isA<Ok<BayarOutcome>>()
            .having((Ok<BayarOutcome> r) => r.value.noBayar, 'no', 'B-002')
            .having((Ok<BayarOutcome> r) => r.value.sisaBaru, 'sisa', 0)
            .having((Ok<BayarOutcome> r) => r.value.keterangan, 'ket', 'LUNAS'),
      );

      // Pay off P-002 (500.000) -> B-003 LUNAS
      final b3 = await pinjamanSvc.bayar(
        noPinjam: 'P-002',
        bayar: 500000,
        tanggal: tgl,
      );
      expect(
        b3,
        isA<Ok<BayarOutcome>>().having(
          (Ok<BayarOutcome> r) => r.value.noBayar,
          'no',
          'B-003',
        ),
      );

      peminjam = (await db.peminjamDao.byId(1))!;
      expect(peminjam.total, 1500000);
      expect(peminjam.bayar, 1500000);
      expect(peminjam.sisa, 0);

      // Delete borrower once SISA == 0 -> succeeds and cascades
      expect(await peminjamSvc.hapus(1), isA<Ok<void>>());
      expect(await db.peminjamDao.getAll(), isEmpty);
      expect(await db.pinjamanDao.getAll(), isEmpty);
      expect(await db.pembayaranDao.getAll(), isEmpty);
    });
  });

  group('F7 Widget tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    testWidgets(
      'PeminjamListScreen filters Lunas/Belum Lunas, prefix search & totals',
      (tester) async {
        tester.view.physicalSize = const Size(500, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final db = AppDatabase.memory();
        final pSvc = PeminjamService(db);
        final lSvc = PinjamanService(db);
        await pSvc.tambah(
          nomor: 1,
          nama: 'Andi',
          jabatan: 'Staf',
          alamat: 'Jl. 1',
          nohp: '081',
        );
        await pSvc.tambah(
          nomor: 2,
          nama: 'Budi',
          jabatan: 'Guru',
          alamat: 'Jl. 2',
          nohp: '082',
        );
        await lSvc.pinjam(
          kodePeminjam: 1,
          jumlah: 200000,
          tanggal: DateTime(2026, 12, 6),
        );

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
              home: const PeminjamListScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Andi'), findsOneWidget);
        expect(find.text('Budi'), findsOneWidget);
        expect(find.text('200.000'), findsWidgets);

        // Filter Lunas -> only Budi
        await tester.tap(find.text('Semua'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lunas').last);
        await tester.pumpAndSettle();
        expect(find.text('Budi'), findsOneWidget);
        expect(find.text('Andi'), findsNothing);

        // Back to Semua & prefix search 'An' -> only Andi
        await tester.tap(find.text('Lunas'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Semua').last);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'An');
        await tester.pump();
        expect(find.text('Andi'), findsOneWidget);
        expect(find.text('Budi'), findsNothing);
      },
    );

    testWidgets('PeminjamFormScreen moves focus on Enter and saves', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 900);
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
            home: const PeminjamFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Nama Lengkap'),
        'Citra',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Peminjam'), findsOneWidget);
      expect(find.text('Data berhasil disimpan!'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final rows = await db.peminjamDao.getAll();
      expect(rows.length, 1);
      expect(rows.first.nama, 'CITRA');
    });

    testWidgets(
      'PinjamanScreen & BayarScreen handle borrow, overpay error, and full payment',
      (tester) async {
        tester.view.physicalSize = const Size(500, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final db = AppDatabase.memory();
        await PeminjamService(db).tambah(
          nomor: 1,
          nama: 'Dewi',
          jabatan: 'Guru',
          alamat: 'Jl. 3',
          nohp: '083',
        );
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
              home: const PinjamanScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('P-001'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nomor Peminjam'),
          '1',
        );
        await tester.pump();
        await tester.enterText(
          find.widgetWithText(TextField, 'Besar Pinjaman'),
          '1000000',
        );
        await tester.pump();

        await tester.ensureVisible(find.text('Simpan'));
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(find.text('Pinjaman tersimpan !'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text('Apakah ingin cetak Bukti Pinjaman?'), findsOneWidget);
        await tester.tap(find.text('Tidak'));
        await tester.pumpAndSettle();

        // Now pump BayarScreen
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildAppTheme(null),
              home: const BayarScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('B-001'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nomor Peminjam'),
          '1',
        );
        await tester.pumpAndSettle();

        // Live overpayment check (> 1.000.000)
        await tester.enterText(
          find.widgetWithText(TextField, 'Bayar'),
          '1200000',
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Jumlah Bayar tidak boleh lebih besar dari Sisa Pinjaman'),
          findsOneWidget,
        );
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        // Valid full payment 1.000.000 -> live status becomes LUNAS
        await tester.enterText(
          find.widgetWithText(TextField, 'Bayar'),
          '1000000',
        );
        await tester.pump();
        expect(find.text('LUNAS'), findsOneWidget);

        await tester.ensureVisible(find.text('Save'));
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('Pembayaran tersimpan!'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text('Apakah ingin cetak kwitansi?'), findsOneWidget);
        await tester.tap(find.text('Tidak'));
        await tester.pumpAndSettle();
      },
    );
  });
}
