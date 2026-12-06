import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/format/dates.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_header.dart';
import '../laporan_models.dart';

/// Converts VB6 DataReport twips into PDF points (`1 pt = 20 twips`).
double tw(num twips) => twips / 20.0;

class ReportFonts {
  const ReportFonts({
    required this.sansRegular,
    required this.sansBold,
    required this.monoRegular,
    required this.monoBold,
  });

  final pw.Font sansRegular;
  final pw.Font sansBold;
  final pw.Font monoRegular;
  final pw.Font monoBold;

  pw.ThemeData toThemeData() =>
      pw.ThemeData.withFont(base: sansRegular, bold: sansBold);

  static ReportFonts builtIn() => ReportFonts(
    sansRegular: pw.Font.helvetica(),
    sansBold: pw.Font.helveticaBold(),
    monoRegular: pw.Font.courier(),
    monoBold: pw.Font.courierBold(),
  );

  static Future<ReportFonts> load() async {
    try {
      final monoReg = await rootBundle.load(
        'assets/fonts/CourierPrime-Regular.ttf',
      );
      final monoBld = await rootBundle.load(
        'assets/fonts/CourierPrime-Bold.ttf',
      );
      return ReportFonts(
        sansRegular: pw.Font.helvetica(),
        sansBold: pw.Font.helveticaBold(),
        monoRegular: pw.Font.ttf(monoReg),
        monoBold: pw.Font.ttf(monoBld),
      );
    } catch (_) {
      return builtIn();
    }
  }
}

pw.Widget buildReportHeader(ReportHeaderData header, ReportFonts fonts) {
  pw.ImageProvider? logoImage;
  final bytes = header.logoBytes;
  if (bytes != null && bytes.isNotEmpty) {
    try {
      logoImage = pw.MemoryImage(bytes);
    } catch (_) {
      logoImage = null;
    }
  }

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: <pw.Widget>[
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: <pw.Widget>[
          if (logoImage != null)
            pw.Container(
              width: tw(900),
              height: tw(900),
              margin: pw.EdgeInsets.only(right: tw(240)),
              child: pw.Image(logoImage, fit: pw.BoxFit.contain),
            )
          else
            pw.SizedBox(width: tw(900), height: tw(900)),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  header.instansi,
                  style: pw.TextStyle(font: fonts.sansBold, fontSize: 15),
                ),
                if (header.alamat.isNotEmpty)
                  pw.Text(
                    header.alamat,
                    style: pw.TextStyle(font: fonts.sansBold, fontSize: 10),
                  ),
                if (header.telpon.isNotEmpty)
                  pw.Text(
                    header.telpon,
                    style: pw.TextStyle(font: fonts.sansBold, fontSize: 10),
                  ),
              ],
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 6),
      pw.Container(height: 1.8, color: PdfColors.black),
      pw.SizedBox(height: 1.5),
      pw.Container(height: 0.6, color: PdfColors.black),
      pw.SizedBox(height: 8),
    ],
  );
}

pw.Widget buildReportFooter(
  pw.Context context,
  DateTime printedAt,
  ReportFonts fonts, {
  String Function(int page, int pages)? rightPageLabel,
}) {
  final dateStr = fmtTgl(printedAt, 'dd/mm/yyyy');
  final pageText = rightPageLabel != null
      ? rightPageLabel(context.pageNumber, context.pagesCount)
      : '${context.pageNumber} dari ${context.pagesCount} Hal';
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: <pw.Widget>[
      pw.Divider(thickness: 0.8, color: PdfColors.black, height: 8),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: <pw.Widget>[
          pw.Text(
            'Tanggal Cetak $dateStr',
            style: pw.TextStyle(font: fonts.sansRegular, fontSize: 8.5),
          ),
          pw.Text(
            pageText,
            style: pw.TextStyle(font: fonts.sansRegular, fontSize: 8.5),
          ),
        ],
      ),
    ],
  );
}

pw.Document createReportDocument(ReportFonts fonts) {
  return pw.Document(theme: fonts.toThemeData());
}

const pw.EdgeInsets reportPageMargin = pw.EdgeInsets.symmetric(
  horizontal: 28,
  vertical: 24,
);

List<pw.Widget> buildReportTableWidgets({
  required List<String> headers,
  required List<List<String>> rows,
  required Map<int, pw.TableColumnWidth> columnWidths,
  required Map<int, pw.Alignment> cellAlignments,
  required ReportFonts fonts,
  List<String>? totalRow,
  double fontSize = 8.5,
}) {
  final children = <pw.Widget>[
    pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerCount: 1,
      columnWidths: columnWidths,
      headerAlignments: cellAlignments,
      cellAlignments: cellAlignments,
      headerStyle: pw.TextStyle(font: fonts.sansBold, fontSize: fontSize),
      cellStyle: pw.TextStyle(font: fonts.sansRegular, fontSize: fontSize),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey200,
        border: pw.Border(
          top: pw.BorderSide(width: 0.8),
          bottom: pw.BorderSide(width: 0.8),
        ),
      ),
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(width: 0.4, color: PdfColors.grey500),
        bottom: pw.BorderSide(width: 0.8),
      ),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3.5),
      headerPadding: const pw.EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 4.5,
      ),
    ),
  ];

  if (totalRow != null) {
    children.add(
      pw.Table(
        columnWidths: columnWidths,
        border: const pw.TableBorder(
          top: pw.BorderSide(width: 0.8),
          bottom: pw.BorderSide(width: 1.0),
        ),
        children: <pw.TableRow>[
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColors.grey100),
            children: <pw.Widget>[
              for (var i = 0; i < totalRow.length; i++)
                pw.Container(
                  alignment: cellAlignments[i] ?? pw.Alignment.centerLeft,
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4.5,
                  ),
                  child: pw.Text(
                    totalRow[i],
                    style: pw.TextStyle(
                      font: fonts.sansBold,
                      fontSize: fontSize,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  return children;
}

/// Reusable PDF preview page backed by `package:printing`'s [PdfPreview].
class ReportPreviewScreen extends StatelessWidget {
  const ReportPreviewScreen({
    super.key,
    required this.title,
    required this.pdfFileName,
    required this.buildPdf,
  });

  final String title;
  final String pdfFileName;
  final FutureOr<Uint8List> Function() buildPdf;

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: Text(title),
      ),
      body: PdfPreview(
        build: (PdfPageFormat _) async => await buildPdf(),
        initialPageFormat: PdfPageFormat.a4,
        canChangeOrientation: false,
        canChangePageFormat: false,
        allowPrinting: true,
        allowSharing: true,
        pdfFileName: pdfFileName,
      ),
    );
  }
}
