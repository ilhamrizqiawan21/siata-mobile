import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/money.dart';
import '../laporan_models.dart';
import 'report_base.dart';

/// Builds PDF bytes for `LAPBANK` (`LAPORAN TRANSAKSI BANK`).
Future<Uint8List> buildLapBankPdf(
  LapBankModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (LapBankRow r) => <String>[
          r.tanggal,
          r.no,
          r.kode,
          fmtAngka(r.setor, model.angkaPattern),
          fmtAngka(r.ambil, model.angkaPattern),
          fmtAngka(r.saldo, model.angkaPattern),
        ],
      )
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: reportPageMargin,
      header: (pw.Context ctx) => buildReportHeader(model.header, f),
      footer: (pw.Context ctx) => buildReportFooter(ctx, model.printedAt, f),
      build: (pw.Context ctx) => <pw.Widget>[
        pw.Center(
          child: pw.Text(
            model.judul,
            style: pw.TextStyle(font: f.sansBold, fontSize: 13),
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Center(
          child: pw.Text(
            model.periode,
            style: pw.TextStyle(font: f.sansBold, fontSize: 9.5),
          ),
        ),
        pw.SizedBox(height: 8),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.5,
          headers: const <String>[
            'TANGGAL',
            'NO',
            'KODE',
            'SETOR',
            'AMBIL',
            'SALDO',
          ],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(70),
            1: pw.FixedColumnWidth(34),
            2: pw.FlexColumnWidth(1.8),
            3: pw.FixedColumnWidth(88),
            4: pw.FixedColumnWidth(88),
            5: pw.FixedColumnWidth(92),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.center,
            2: pw.Alignment.centerLeft,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
            5: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            '',
            '',
            'JUMLAH',
            fmtAngka(model.totalSetor, model.angkaPattern),
            fmtAngka(model.totalAmbil, model.angkaPattern),
            '',
          ],
        ),
      ],
    ),
  );
  return doc.save();
}

/// Builds PDF bytes for `LAPBAYAR` (`LAPORAN TRANSAKSI PEMBAYARAN HUTANG`).
Future<Uint8List> buildLapBayarPdf(
  LapBayarModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (LapBayarRow r) => <String>[
          r.tanggal,
          r.noBayar,
          r.nama,
          r.noPinjam,
          fmtAngka(r.bayar, model.angkaPattern),
        ],
      )
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: reportPageMargin,
      header: (pw.Context ctx) => buildReportHeader(model.header, f),
      footer: (pw.Context ctx) => buildReportFooter(ctx, model.printedAt, f),
      build: (pw.Context ctx) => <pw.Widget>[
        pw.Center(
          child: pw.Text(
            model.judul,
            style: pw.TextStyle(font: f.sansBold, fontSize: 12.5),
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Center(
          child: pw.Text(
            model.periode,
            style: pw.TextStyle(font: f.sansBold, fontSize: 9.5),
          ),
        ),
        pw.SizedBox(height: 8),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.5,
          headers: const <String>[
            'TANGGAL',
            'NO BAYAR',
            'NAMA',
            'NO PINJAM',
            'BAYAR',
          ],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(76),
            1: pw.FixedColumnWidth(66),
            2: pw.FlexColumnWidth(2.2),
            3: pw.FixedColumnWidth(76),
            4: pw.FixedColumnWidth(108),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerLeft,
            3: pw.Alignment.centerLeft,
            4: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            '',
            '',
            'JUMLAH',
            '',
            fmtAngka(model.totalBayar, model.angkaPattern),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}

/// Builds PDF bytes for `LAPPINJAMAN` (3 filter titles).
Future<Uint8List> buildLapPinjamanPdf(
  LapPinjamanModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (LapPinjamanRow r) => <String>[
          r.kode,
          r.namaPeminjam,
          fmtAngka(r.totalPinjam, model.angkaPattern),
          fmtAngka(r.terbayar, model.angkaPattern),
          fmtAngka(r.sisaPinjaman, model.angkaPattern),
        ],
      )
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: reportPageMargin,
      header: (pw.Context ctx) => buildReportHeader(model.header, f),
      footer: (pw.Context ctx) => buildReportFooter(ctx, model.printedAt, f),
      build: (pw.Context ctx) => <pw.Widget>[
        pw.Center(
          child: pw.Text(
            model.judul,
            style: pw.TextStyle(font: f.sansBold, fontSize: 12.5),
          ),
        ),
        pw.SizedBox(height: 10),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.5,
          headers: const <String>[
            'KODE',
            'NAMA PEMINJAM',
            'TOTAL PINJAM',
            'TERBAYAR',
            'SISA PINJAMAN',
          ],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(48),
            1: pw.FlexColumnWidth(2.0),
            2: pw.FixedColumnWidth(98),
            3: pw.FixedColumnWidth(98),
            4: pw.FixedColumnWidth(98),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.center,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            '',
            'TOTAL',
            fmtAngka(model.totalPinjam, model.angkaPattern),
            fmtAngka(model.totalTerbayar, model.angkaPattern),
            fmtAngka(model.totalSisa, model.angkaPattern),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}
