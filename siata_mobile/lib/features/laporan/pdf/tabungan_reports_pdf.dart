import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/money.dart';
import '../laporan_models.dart';
import 'report_base.dart';

/// Builds PDF bytes for `LAPTRANS` (`LAPORAN TRANSAKSI`).
Future<Uint8List> buildLapTransPdf(
  LapTransModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (LapTransRow r) => <String>[
          r.tanggal,
          r.no,
          r.nama,
          r.kelas,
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
        if (model.kelasFilter.isNotEmpty &&
            model.kelasFilter != 'Semua') ...<pw.Widget>[
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text(
              'Kelas : ${model.kelasFilter}',
              style: pw.TextStyle(font: f.sansRegular, fontSize: 9),
            ),
          ),
        ],
        pw.SizedBox(height: 8),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.0,
          headers: const <String>[
            'TANGGAL',
            'NO',
            'NAMA',
            'KLS',
            'KODE',
            'SETOR',
            'AMBIL',
            'SALDO',
          ],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(58),
            1: pw.FixedColumnWidth(32),
            2: pw.FlexColumnWidth(2.2),
            3: pw.FixedColumnWidth(38),
            4: pw.FixedColumnWidth(58),
            5: pw.FixedColumnWidth(68),
            6: pw.FixedColumnWidth(68),
            7: pw.FixedColumnWidth(72),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.center,
            2: pw.Alignment.centerLeft,
            3: pw.Alignment.center,
            4: pw.Alignment.centerLeft,
            5: pw.Alignment.centerRight,
            6: pw.Alignment.centerRight,
            7: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            '',
            '',
            'JUMLAH',
            '',
            '',
            fmtAngka(model.totalSetor, model.angkaPattern),
            fmtAngka(model.totalAmbil, model.angkaPattern),
            '',
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          model.legend,
          style: pw.TextStyle(font: f.sansRegular, fontSize: 7.5),
        ),
      ],
    ),
  );
  return doc.save();
}

/// Builds PDF bytes for `DataReport1` (`REKAP TABUNGAN`).
Future<Uint8List> buildRekapTabunganPdf(
  RekapTabunganModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (RekapTabunganRow r) => <String>[
          r.tanggal,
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
      footer: (pw.Context ctx) => buildReportFooter(
        ctx,
        model.printedAt,
        f,
        rightPageLabel: (int page, int pages) =>
            'Hal $page dari $pages Halaman',
      ),
      build: (pw.Context ctx) => <pw.Widget>[
        pw.Center(
          child: pw.Text(
            model.judul,
            style: pw.TextStyle(font: f.sansBold, fontSize: 13),
          ),
        ),
        pw.SizedBox(height: 8),
        _infoLine('Nomor', model.nomor, f),
        _infoLine('N a m a', model.nama, f),
        _infoLine('Kelas', model.kelas, f),
        _infoLine('Alamat', model.alamat, f),
        pw.SizedBox(height: 8),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.5,
          headers: const <String>['TANGGAL', 'KODE', 'SETOR', 'AMBIL', 'SALDO'],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(84),
            1: pw.FlexColumnWidth(1.8),
            2: pw.FixedColumnWidth(90),
            3: pw.FixedColumnWidth(90),
            4: pw.FixedColumnWidth(96),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            'JUMLAH',
            '',
            fmtAngka(model.totalSetor, model.angkaPattern),
            fmtAngka(model.totalAmbil, model.angkaPattern),
            '',
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          model.legend,
          style: pw.TextStyle(font: f.sansRegular, fontSize: 7.5),
        ),
      ],
    ),
  );
  return doc.save();
}

/// Builds PDF bytes for `REKAPKELAS` (`REKAP SALDO` / `REKAP SALDO KELAS <k>`).
Future<Uint8List> buildRekapKelasPdf(
  RekapKelasModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  final rows = model.rows
      .map(
        (RekapKelasRow r) => <String>[
          r.nomor,
          r.nama,
          r.kelas,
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
        pw.SizedBox(height: 10),
        ...buildReportTableWidgets(
          fonts: f,
          fontSize: 8.5,
          headers: const <String>['NOMOR', 'NAMA', 'KELAS', 'SALDO'],
          rows: rows,
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(65),
            1: pw.FlexColumnWidth(2.5),
            2: pw.FixedColumnWidth(85),
            3: pw.FixedColumnWidth(115),
          },
          cellAlignments: const <int, pw.Alignment>{
            0: pw.Alignment.center,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.center,
            3: pw.Alignment.centerRight,
          },
          totalRow: <String>[
            '',
            'TOTAL SALDO',
            '',
            fmtAngka(model.totalSaldo, model.angkaPattern),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}

pw.Widget _infoLine(String label, String value, ReportFonts f) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 2),
  child: pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: <pw.Widget>[
      pw.SizedBox(
        width: 68,
        child: pw.Text(
          label,
          style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
        ),
      ),
      pw.Text(': ', style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5)),
      pw.Expanded(
        child: pw.Text(
          value,
          style: pw.TextStyle(font: f.sansBold, fontSize: 9.5),
        ),
      ),
    ],
  ),
);
