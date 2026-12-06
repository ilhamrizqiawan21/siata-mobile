import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/prefs/print_settings.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/laporan/lap_pinjaman_screen.dart';
import 'package:siata_mobile/features/laporan/laporan_models.dart';
import 'package:siata_mobile/features/laporan/laporan_screen.dart';
import 'package:siata_mobile/features/laporan/laporan_service.dart';
import 'package:siata_mobile/features/laporan/pdf/bank_bayar_reports_pdf.dart';
import 'package:siata_mobile/features/laporan/pdf/tabungan_reports_pdf.dart';
import 'package:siata_mobile/features/laporan/pdf/voucher_reports_pdf.dart';
import 'package:siata_mobile/features/laporan/rekap_kelas_screen.dart';
import 'package:siata_mobile/features/laporan/rekap_siswa_screen.dart';

const ReportHeaderData _testHeader = ReportHeaderData(
  instansi: 'SDN GARUDA',
  alamat: 'Jl. Merdeka No. 1',
  telpon: '021-5550100',
);

bool _isValidPdf(Uint8List bytes) {
  if (bytes.length < 100) return false;
  return ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-';
}

int _pdfPageCount(Uint8List bytes) {
  final text = latin1.decode(bytes);
  return RegExp(r'/Type\s*/Page\b').allMatches(text).length;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
  });

  group('Pure report models & PDF generation (empty and multi-page)', () {
    final start = DateTime(2026, 12, 1);
    final end = DateTime(2026, 12, 6);
    final printed = DateTime(2026, 12, 6);

    test('LAPTRANS model and PDF (empty & multi-page)', () async {
      final empty = buildLaporanTransaksiModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        kelasFilter: 'Semua',
        inputRows: const <LapTransInputRow>[],
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(empty.judul, 'LAPORAN TRANSAKSI');
      expect(empty.periode, 'Periode 01/12/2026 - 06/12/2026');
      expect(empty.totalSetor, 0);
      expect(empty.totalAmbil, 0);
      final emptyBytes = await buildLapTransPdf(empty);
      expect(_isValidPdf(emptyBytes), isTrue);

      final many = buildLaporanTransaksiModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        kelasFilter: '1A',
        inputRows: List<LapTransInputRow>.generate(
          65,
          (int i) => LapTransInputRow(
            isoTanggal: '2026-12-06',
            nomor: i + 1,
            nama: 'Siswa Ke ${i + 1}',
            kelas: '1A',
            trx: 'SETORAN',
            setor: 10000,
            ambil: 2500,
            saldo: (i + 1) * 7500,
          ),
        ),
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(many.totalSetor, 650000);
      expect(many.totalAmbil, 162500);
      final manyBytes = await buildLapTransPdf(many);
      expect(_isValidPdf(manyBytes), isTrue);
      expect(_pdfPageCount(manyBytes), greaterThan(1));
    });

    test('DataReport1 (REKAP TABUNGAN) model and PDF', () async {
      final empty = buildRekapTabunganModel(
        header: _testHeader,
        nomor: 1,
        nama: 'Budi',
        kelas: '1A',
        alamat: 'Bandung',
        inputRows: const <RekapTabunganInputRow>[],
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(empty.judul, 'REKAP TABUNGAN');
      expect(_isValidPdf(await buildRekapTabunganPdf(empty)), isTrue);

      final many = buildRekapTabunganModel(
        header: _testHeader,
        nomor: 1,
        nama: 'Budi',
        kelas: '1A',
        alamat: 'Bandung',
        inputRows: List<RekapTabunganInputRow>.generate(
          60,
          (int i) => RekapTabunganInputRow(
            isoTanggal: '2026-12-06',
            trx: 'SETORAN',
            setor: 5000,
            ambil: 1000,
            saldo: (i + 1) * 4000,
          ),
        ),
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(many.totalSetor, 300000);
      expect(many.totalAmbil, 60000);
      final manyBytes = await buildRekapTabunganPdf(many);
      expect(_isValidPdf(manyBytes), isTrue);
      expect(_pdfPageCount(manyBytes), greaterThan(1));
    });

    test('REKAPKELAS model and PDF (Semua vs filtered)', () async {
      final all = buildRekapKelasModel(
        header: _testHeader,
        kelasFilter: 'Semua',
        inputRows: const <RekapKelasInputRow>[],
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(all.judul, 'REKAP SALDO');
      expect(_isValidPdf(await buildRekapKelasPdf(all)), isTrue);

      final filtered = buildRekapKelasModel(
        header: _testHeader,
        kelasFilter: '2B',
        inputRows: List<RekapKelasInputRow>.generate(
          60,
          (int i) => RekapKelasInputRow(
            nomor: i + 1,
            nama: 'Nasabah ${i + 1}',
            kelas: '2B',
            saldo: 15000,
          ),
        ),
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(filtered.judul, 'REKAP SALDO KELAS 2B');
      expect(filtered.totalSaldo, 900000);
      final filteredBytes = await buildRekapKelasPdf(filtered);
      expect(_isValidPdf(filteredBytes), isTrue);
      expect(_pdfPageCount(filteredBytes), greaterThan(1));
    });

    test('LAPBANK model and PDF (empty & multi-page)', () async {
      final empty = buildLaporanBankModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        inputRows: const <LapBankInputRow>[],
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(empty.judul, 'LAPORAN TRANSAKSI BANK');
      expect(_isValidPdf(await buildLapBankPdf(empty)), isTrue);

      final many = buildLaporanBankModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        inputRows: List<LapBankInputRow>.generate(
          60,
          (int i) => LapBankInputRow(
            no: i + 1,
            isoTanggal: '2026-12-06',
            kode: i.isEven ? 'SETORAN' : 'BUNGA BANK',
            setor: 100000,
            ambil: 0,
            saldo: (i + 1) * 100000,
          ),
        ),
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(many.totalSetor, 6000000);
      final manyBytes = await buildLapBankPdf(many);
      expect(_isValidPdf(manyBytes), isTrue);
      expect(_pdfPageCount(manyBytes), greaterThan(1));
    });

    test('LAPBAYAR model and PDF (empty & multi-page)', () async {
      final empty = buildLaporanBayarModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        inputRows: const <LapBayarInputRow>[],
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(empty.judul, 'LAPORAN TRANSAKSI PEMBAYARAN HUTANG');
      expect(_isValidPdf(await buildLapBayarPdf(empty)), isTrue);

      final many = buildLaporanBayarModel(
        header: _testHeader,
        startDate: start,
        endDate: end,
        inputRows: List<LapBayarInputRow>.generate(
          60,
          (int i) => LapBayarInputRow(
            isoTanggal: '2026-12-06',
            noBayar: 'B-${(i + 1).toString().padLeft(3, '0')}',
            nama: 'Peminjam ${i + 1}',
            noPinjam: 'P-${(i + 1).toString().padLeft(3, '0')}',
            bayar: 25000,
          ),
        ),
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(many.totalBayar, 1500000);
      final manyBytes = await buildLapBayarPdf(many);
      expect(_isValidPdf(manyBytes), isTrue);
      expect(_pdfPageCount(manyBytes), greaterThan(1));
    });

    test('LAPPINJAMAN 3 exact titles and PDF', () async {
      expect(
        LapPinjamanFilter.semua.reportTitle,
        'LAPORAN REKAPITULASI PINJAMAN',
      );
      expect(
        LapPinjamanFilter.lunas.reportTitle,
        'LAPORAN REKAPITULASI PINJAMAN (LUNAS)',
      );
      expect(
        LapPinjamanFilter.belumLunas.reportTitle,
        'LAPORAN REKAPITULASI TUNGGAKAN PINJAMAN',
      );

      final model = buildLapPinjamanModel(
        header: _testHeader,
        filter: LapPinjamanFilter.belumLunas,
        inputRows: List<LapPinjamanInputRow>.generate(
          60,
          (int i) => LapPinjamanInputRow(
            kode: i + 1,
            namaPeminjam: 'Guru ${i + 1}',
            totalPinjam: 500000,
            terbayar: 200000,
            sisaPinjaman: 300000,
          ),
        ),
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(model.totalPinjam, 30000000);
      expect(model.totalTerbayar, 12000000);
      expect(model.totalSisa, 18000000);
      final bytes = await buildLapPinjamanPdf(model);
      expect(_isValidPdf(bytes), isTrue);
      expect(_pdfPageCount(bytes), greaterThan(1));
    });

    test('BUKTI PINJAMAN & KWITANSI models and PDFs', () async {
      final bukti = buildBuktiPinjamanModel(
        header: _testHeader,
        nomor: 'P-001',
        namaPeminjam: 'Ani',
        jumlah: 500000,
        isoTanggalPinjam: '2026-12-06',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(bukti.judul, 'BUKTI PINJAMAN');
      expect(bukti.jumlahFormatted, 'Rp 500.000,-');
      expect(bukti.terbilang, 'Lima Ratus Ribu RUPIAH');
      expect(bukti.tglPinjamFormatted, '06-12-2026');
      expect(_isValidPdf(await buildBuktiPinjamanPdf(bukti)), isTrue);

      final kwitansi = buildKwitansiModel(
        header: _testHeader,
        nomorBayar: 'B-001',
        namaPeminjam: 'Ani',
        noPinjam: 'P-001',
        isoTanggalPinjam: '2026-12-01',
        isoTanggalBayar: '2026-12-06',
        bayar: 200000,
        tglPattern: 'dd/mm/yyyy',
        angkaPattern: '#,##0',
        printedAt: printed,
      );
      expect(kwitansi.judul, 'K W I T A N S I');
      expect(kwitansi.uangSejumlah, 'Dua Ratus Ribu RUPIAH');
      expect(
        kwitansi.untukPembayaran,
        'ANGSURAN PINJAMAN DENGAN NOMOR PINJAMAN P-001 TGL PINJAM 01/12/2026',
      );
      expect(kwitansi.jumlahFormatted, 'Rp 200.000,-');
      expect(_isValidPdf(await buildKwitansiPdf(kwitansi)), isTrue);
    });
  });

  group('LaporanService DB queries', () {
    late AppDatabase db;
    late LaporanService service;

    setUp(() {
      db = AppDatabase.memory();
      service = LaporanService(
        db,
        loadPrintSettings: () async => const PrintSettings(),
        loadFallbackLogo: () async => null,
      );
    });

    tearDown(() async => db.close());

    test(
      'LAPBAYAR uses JOIN PEMINJAM.NOMOR = PEMBAYARAN.KODE (no cartesian)',
      () async {
        await db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: const Value<int>(1),
            nama: 'BUDI',
            total: const Value<int>(500000),
            bayar: const Value<int>(0),
            sisa: const Value<int>(500000),
          ),
        );
        await db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: const Value<int>(2),
            nama: 'SITI',
            total: const Value<int>(300000),
            bayar: const Value<int>(100000),
            sisa: const Value<int>(200000),
          ),
        );
        await db.pembayaranDao.insertRow(
          PembayaranTableCompanion.insert(
            no: 'B-001',
            tanggal: '2026-12-06',
            noTrans: 'P-002',
            kode: 2,
            pinjaman: 300000,
            setoran: 100000,
            sisa: 200000,
            keterangan: 'BELUM LUNAS',
          ),
        );

        final model = await service.buildLapBayar(
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 31),
        );
        expect(model.rows.length, 1);
        expect(model.rows.single.noBayar, 'B-001');
        expect(model.rows.single.nama, 'SITI');
        expect(model.rows.single.noPinjam, 'P-002');
        expect(model.rows.single.bayar, 100000);
        expect(model.totalBayar, 100000);
      },
    );

    test(
      'FRMSISWA validates empty nomor and filters student transactions',
      () async {
        final errRes = await service.buildRekapTabungan('   ');
        expect(errRes, isA<Err<RekapTabunganModel>>());
        final err = errRes as Err<RekapTabunganModel>;
        expect(err.judul, 'Error');
        expect(err.pesan, 'Nomor belum di isi!');

        await db.nasabahDao.insertRow(
          NasabahTableCompanion.insert(
            nomor: const Value<int>(10),
            nama: 'ANDI',
            kelas: const Value<String>('3A'),
            alamat: const Value<String>('Jl. Melati'),
            saldo: const Value<int>(75000),
          ),
        );
        await db.transaksiDao.insertRow(
          TransaksiTableCompanion.insert(
            urut: '202612060001',
            nomor: 10,
            tanggal: '2026-12-06',
            trx: 'SETORAN',
            kelas: '3A',
            setor: const Value<int>(100000),
            ambil: const Value<int>(0),
            saldo: 100000,
          ),
        );
        await db.transaksiDao.insertRow(
          TransaksiTableCompanion.insert(
            urut: '202612060002',
            nomor: 10,
            tanggal: '2026-12-06',
            trx: 'TARIKAN',
            kelas: '3A',
            setor: const Value<int>(0),
            ambil: const Value<int>(25000),
            saldo: 75000,
          ),
        );

        final okRes = await service.buildRekapTabungan('10');
        expect(okRes, isA<Ok<RekapTabunganModel>>());
        final model = (okRes as Ok<RekapTabunganModel>).value;
        expect(model.nama, 'ANDI');
        expect(model.kelas, '3A');
        expect(model.rows.length, 2);
        expect(model.totalSetor, 100000);
        expect(model.totalAmbil, 25000);
      },
    );

    test(
      'LAPPINJAMAN filters Semua / Lunas / Belum Lunas with exact titles',
      () async {
        await db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: const Value<int>(1),
            nama: 'LUNAS_USER',
            total: const Value<int>(100000),
            bayar: const Value<int>(100000),
            sisa: const Value<int>(0),
          ),
        );
        await db.peminjamDao.insertRow(
          PeminjamTableCompanion.insert(
            nomor: const Value<int>(2),
            nama: 'TUNGGAK_USER',
            total: const Value<int>(200000),
            bayar: const Value<int>(50000),
            sisa: const Value<int>(150000),
          ),
        );

        final semua = await service.buildLapPinjaman(LapPinjamanFilter.semua);
        expect(semua.judul, 'LAPORAN REKAPITULASI PINJAMAN');
        expect(semua.rows.length, 2);

        final lunas = await service.buildLapPinjaman(LapPinjamanFilter.lunas);
        expect(lunas.judul, 'LAPORAN REKAPITULASI PINJAMAN (LUNAS)');
        expect(lunas.rows.map((LapPinjamanRow r) => r.namaPeminjam), <String>[
          'LUNAS_USER',
        ]);

        final belum = await service.buildLapPinjaman(
          LapPinjamanFilter.belumLunas,
        );
        expect(belum.judul, 'LAPORAN REKAPITULASI TUNGGAKAN PINJAMAN');
        expect(belum.rows.map((LapPinjamanRow r) => r.namaPeminjam), <String>[
          'TUNGGAK_USER',
        ]);
      },
    );
  });

  group('Filter screens widget tests', () {
    testWidgets('RekapSiswaScreen shows exact error when Nomor is empty', (
      WidgetTester tester,
    ) async {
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
            home: const RekapSiswaScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Nomor belum di isi!'), findsOneWidget);

      await tester.tap(find.text('OK').last);
      await tester.pumpAndSettle();
    });

    testWidgets('LaporanScreen hides Kelas for bank/bayar modes', (
      WidgetTester tester,
    ) async {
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
            home: const LaporanScreen(jenis: LaporanJenis.harian),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Kelas'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: buildAppTheme(null),
            home: const LaporanScreen(jenis: LaporanJenis.bank),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Kelas'), findsNothing);
    });

    testWidgets(
      'RekapKelasScreen and LapPinjamanScreen render filter options',
      (WidgetTester tester) async {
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
              home: const RekapKelasScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Pilih Kelas'), findsOneWidget);
        expect(find.text('Semua'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildAppTheme(null),
              home: const LapPinjamanScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Tampilkan Pinjaman'), findsOneWidget);
        expect(find.text('Semua'), findsOneWidget);
      },
    );
  });
}
