import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../laporan_models.dart';
import 'report_base.dart';

/// Builds PDF bytes for `PINJAMAN` (`BUKTI PINJAMAN`).
Future<Uint8List> buildBuktiPinjamanPdf(
  BuktiPinjamanModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: reportPageMargin,
      build: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          buildReportHeader(model.header, f),
          pw.Center(
            child: pw.Text(
              model.judul,
              style: pw.TextStyle(font: f.sansBold, fontSize: 13),
            ),
          ),
          pw.SizedBox(height: tw(300)),
          _voucherRow('Nomor', model.nomor, f, monoValue: true),
          _voucherRow('Nama Peminjam', model.namaPeminjam, f, boldValue: true),
          _voucherRow(
            'Jumlah',
            model.jumlahFormatted,
            f,
            boldValue: true,
            monoValue: true,
          ),
          pw.SizedBox(height: 2),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.SizedBox(
                width: tw(2300),
                child: pw.Text(
                  'Terbilang',
                  style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
                ),
              ),
              pw.Text(
                ': ',
                style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
              ),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    border: pw.Border.all(color: PdfColors.black, width: 0.7),
                  ),
                  child: pw.Text(
                    model.terbilang,
                    style: pw.TextStyle(font: f.monoBold, fontSize: 9.5),
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: tw(480)),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Text(
                      '',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Pemberi Pinjaman',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: tw(800)),
                    pw.Text(
                      '( ____________________ )',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Text(
                      'Tgl. Pinjaman ${model.tglPinjamFormatted}',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Peminjam',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: tw(800)),
                    pw.Text(
                      '( ${model.namaPeminjam} )',
                      style: pw.TextStyle(font: f.sansBold, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.Spacer(),
          buildReportFooter(ctx, model.printedAt, f),
        ],
      ),
    ),
  );
  return doc.save();
}

/// Builds PDF bytes for `PEMBAYARAN` (`K W I T A N S I`).
Future<Uint8List> buildKwitansiPdf(
  KwitansiModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = createReportDocument(f);

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: reportPageMargin,
      build: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          buildReportHeader(model.header, f),
          pw.Center(
            child: pw.Text(
              model.judul,
              style: pw.TextStyle(font: f.sansBold, fontSize: 13),
            ),
          ),
          pw.SizedBox(height: tw(280)),
          _voucherRow('Nomor', model.nomor, f, monoValue: true),
          _voucherRow(
            'Telah terima dari',
            model.telahTerimaDari,
            f,
            boldValue: true,
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.SizedBox(
                  width: tw(2300),
                  child: pw.Text(
                    'Uang sejumlah',
                    style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
                  ),
                ),
                pw.Text(
                  ': ',
                  style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
                ),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey100,
                      border: pw.Border.all(color: PdfColors.black, width: 0.7),
                    ),
                    child: pw.Text(
                      model.uangSejumlah,
                      style: pw.TextStyle(font: f.monoBold, fontSize: 9.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _voucherRow('Untuk pembayaran', model.untukPembayaran, f),
          pw.SizedBox(height: tw(200)),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black, width: 1.0),
                  ),
                  child: pw.Row(
                    children: <pw.Widget>[
                      pw.Text(
                        'JUMLAH : ',
                        style: pw.TextStyle(font: f.sansBold, fontSize: 11),
                      ),
                      pw.Expanded(
                        child: pw.Text(
                          model.jumlahFormatted,
                          style: pw.TextStyle(font: f.monoBold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Expanded(
                flex: 2,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Text(
                      'Tgl. Bayar ${model.tglBayarFormatted}',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Penerima',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                    pw.SizedBox(height: tw(800)),
                    pw.Text(
                      '( ____________________ )',
                      style: pw.TextStyle(font: f.sansRegular, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.Spacer(),
          buildReportFooter(ctx, model.printedAt, f),
        ],
      ),
    ),
  );
  return doc.save();
}

pw.Widget _voucherRow(
  String label,
  String value,
  ReportFonts f, {
  bool boldValue = false,
  bool monoValue = false,
}) {
  final font = monoValue
      ? (boldValue ? f.monoBold : f.monoRegular)
      : (boldValue ? f.sansBold : f.sansRegular);
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.SizedBox(
          width: tw(2300),
          child: pw.Text(
            label,
            style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
          ),
        ),
        pw.Text(': ', style: pw.TextStyle(font: f.sansRegular, fontSize: 10)),
        pw.Expanded(
          child: pw.Text(value, style: pw.TextStyle(font: font, fontSize: 10)),
        ),
      ],
    ),
  );
}
