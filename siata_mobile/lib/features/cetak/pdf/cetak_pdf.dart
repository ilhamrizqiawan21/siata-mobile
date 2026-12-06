import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/money.dart';
import '../../../core/prefs/print_settings.dart';
import '../../laporan/pdf/report_base.dart';
import '../cetak_service.dart';

// TODO(spec): If assets/fonts/CourierPrime-*.ttf is missing at runtime,
// ReportFonts.load() falls back to pw.Font.courier().

const double _courierCharWidthFactor = 0.6;
const double _lineHeightFactor = 1.45;

/// Generates the passbook transaction PDF (`PrintBuku`) using monospace
/// coordinates `M0`, `M1`, `M2`, `K1..K7`, and `SIZE` from [PrintSettings].
Future<Uint8List> buildPrintBukuPdf(
  PrintBukuModel model, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final s = model.settings;
  final fontSize = s.size.clamp(2, 20).toDouble();
  final charW = fontSize * _courierCharWidthFactor;
  final lineH = fontSize * _lineHeightFactor;

  final maxCol = math.max(s.m2, s.k7 + 10);
  final pageW = (s.m1 + maxCol) * charW;
  final maxLine = model.rows.fold<int>(
    s.m2,
    (int prev, BukuTabunganRow r) => math.max(prev, r.lineNumber),
  );
  final pageH = (s.m0 + maxLine + 4) * lineH;

  final doc = pw.Document();
  final style = pw.TextStyle(font: f.monoRegular, fontSize: fontSize);

  double colX(int col) => (s.m1 + col) * charW;
  double rightBoxWidth(int startCol, int nextCol) {
    final cols = nextCol - startCol - 1;
    return (cols > 2 ? cols : 12) * charW;
  }

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(pageW, pageH),
      margin: pw.EdgeInsets.zero,
      build: (pw.Context _) {
        return pw.Stack(
          children: <pw.Widget>[
            for (final r in model.rows) ...<pw.Widget>[
              pw.Positioned(
                left: colX(s.k1),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Text(
                  r.lineNumber.toString().padLeft(2, '0'),
                  style: style,
                ),
              ),
              pw.Positioned(
                left: colX(s.k2),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Text(r.tanggal, style: style),
              ),
              pw.Positioned(
                left: colX(s.k3),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Text(r.kodeTrx, style: style),
              ),
              pw.Positioned(
                left: colX(s.k4),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Container(
                  width: rightBoxWidth(s.k4, s.k5),
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(r.setor, style: style),
                ),
              ),
              pw.Positioned(
                left: colX(s.k5),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Container(
                  width: rightBoxWidth(s.k5, s.k6),
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(r.ambil, style: style),
                ),
              ),
              pw.Positioned(
                left: colX(s.k6),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Container(
                  width: rightBoxWidth(s.k6, s.k7),
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(r.saldo, style: style),
                ),
              ),
              pw.Positioned(
                left: colX(s.k7),
                top: (s.m0 + r.lineNumber - 1) * lineH,
                child: pw.Text(r.paraf, style: style),
              ),
            ],
          ],
        );
      },
    ),
  );

  return doc.save();
}

/// Generates A4 PDF for `Identitas Buku Tabungan` with `I1`/`I2` offsets.
Future<Uint8List> buildMasterIdentitasPdf(
  MasterBukuPreview preview, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final s = preview.settings;
  final fontSize = s.size.clamp(6, 20).toDouble();
  final charW = fontSize * _courierCharWidthFactor;
  final lineH = fontSize * _lineHeightFactor;
  final offsetX = (s.i1 < 0 ? 0 : s.i1) * charW;
  final offsetY = (s.i2 < 0 ? 0 : s.i2) * lineH;

  final doc = pw.Document();
  final style = pw.TextStyle(font: f.monoBold, fontSize: fontSize);

  const itemsPerPage = 4;
  for (var i = 0; i < preview.items.length; i += itemsPerPage) {
    final chunk = preview.items.sublist(
      i,
      math.min(i + itemsPerPage, preview.items.length),
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context _) {
          return pw.Padding(
            padding: pw.EdgeInsets.only(left: offsetX, top: offsetY),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                for (final item in chunk)
                  pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 28),
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColors.grey400,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text('No. Rek : ${item.nomor}', style: style),
                        pw.Text(item.nama, style: style),
                        pw.Text('> ${item.kelas} <', style: style),
                        if (item.alamat.isNotEmpty)
                          pw.Text(item.alamat, style: style),
                        pw.Text(item.sekolah, style: style),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  return doc.save();
}

/// Generates A4 PDF template for `Master Sampul Tabungan`.
Future<Uint8List> buildMasterSampulPdf(
  MasterBukuPreview preview, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = pw.Document();

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (pw.Context _) {
        return pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(
              color: PdfColors.black,
              width: 1,
              style: pw.BorderStyle.dashed,
            ),
          ),
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              pw.Center(
                child: pw.Text(
                  'MASTER SAMPUL BUKU TABUNGAN',
                  style: pw.TextStyle(font: f.sansBold, fontSize: 16),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  preview.instansi,
                  style: pw.TextStyle(font: f.sansBold, fontSize: 14),
                ),
              ),
              if (preview.alamatInstansi.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    preview.alamatInstansi,
                    style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
                  ),
                ),
              if (preview.telponInstansi.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    preview.telponInstansi,
                    style: pw.TextStyle(font: f.sansRegular, fontSize: 10),
                  ),
                ),
              pw.SizedBox(height: 24),
              pw.Divider(borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 16),
              pw.Text(
                'IDENTITAS PENABUNG',
                style: pw.TextStyle(font: f.sansBold, fontSize: 12),
              ),
              pw.SizedBox(height: 12),
              for (final label in const <String>[
                'No. Rekening  : ........................................',
                'Nama          : ........................................',
                'Kelas         : ........................................',
                'Alamat        : ........................................',
              ])
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Text(
                    label,
                    style: pw.TextStyle(font: f.monoRegular, fontSize: 11),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  return doc.save();
}

/// Generates A4 PDF template for `Master Buku Tabungan`.
Future<Uint8List> buildMasterBukuPdf(
  MasterBukuPreview preview, {
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final doc = pw.Document();
  final maxLines = preview.settings.m2.clamp(10, 70);
  final rows = List<List<String>>.generate(
    maxLines,
    (int i) => <String>['${i + 1}', '', '', '', '', '', ''],
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      build: (pw.Context _) => <pw.Widget>[
        pw.Center(
          child: pw.Text(
            'MASTER BUKU TABUNGAN - ${preview.instansi}',
            style: pw.TextStyle(font: f.sansBold, fontSize: 13),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: const <String>[
            'NO',
            'TANGGAL',
            'KODE',
            'SETOR',
            'AMBIL',
            'SALDO',
            'PARAF',
          ],
          data: rows,
          headerStyle: pw.TextStyle(font: f.sansBold, fontSize: 8.5),
          cellStyle: pw.TextStyle(font: f.monoRegular, fontSize: 8),
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FixedColumnWidth(26),
            1: pw.FixedColumnWidth(72),
            2: pw.FixedColumnWidth(36),
            3: pw.FlexColumnWidth(1),
            4: pw.FlexColumnWidth(1),
            5: pw.FlexColumnWidth(1.1),
            6: pw.FixedColumnWidth(54),
          },
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 3,
            vertical: 2.5,
          ),
          border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
        ),
      ],
    ),
  );

  return doc.save();
}

/// Generates thermal receipt PDF (`Struk`) with 58 mm or 80 mm paper width
/// and `STRUKATAS` / `STRUKKIRI` mm offsets.
Future<Uint8List> buildStrukPdf(
  StrukModel model, {
  double paperWidthMm = 58,
  ReportFonts? fonts,
}) async {
  final f = fonts ?? await ReportFonts.load();
  final s = model.settings;
  final topMm = s.strukAtas < 0 ? 0.0 : s.strukAtas.toDouble();
  final leftMm = s.strukKiri < 0 ? 0.0 : s.strukKiri.toDouble();
  final pageWidth = paperWidthMm * PdfPageFormat.mm;
  final pageHeight = (120 + topMm) * PdfPageFormat.mm;

  final fontSize = paperWidthMm <= 60 ? 7.0 : 8.0;
  final labelWidth = paperWidthMm <= 60 ? 58.0 : 66.0;
  final divider = CetakService.formatStrukDivider(
    paperWidthMm: paperWidthMm,
    leftOffsetMm: s.strukKiri,
    fontSize: fontSize,
  );
  final regular = pw.TextStyle(font: f.monoRegular, fontSize: fontSize);
  final bold = pw.TextStyle(font: f.monoBold, fontSize: fontSize);

  pw.Widget kv(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.SizedBox(
          width: labelWidth,
          child: pw.Text(label, style: regular),
        ),
        pw.Expanded(child: pw.Text(': $value', style: regular)),
      ],
    );
  }

  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(pageWidth, pageHeight),
      margin: pw.EdgeInsets.only(
        top: (4 + topMm) * PdfPageFormat.mm,
        left: (2 + leftMm) * PdfPageFormat.mm,
        right: 2 * PdfPageFormat.mm,
        bottom: 4 * PdfPageFormat.mm,
      ),
      build: (pw.Context _) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            pw.Center(child: pw.Text(model.instansi, style: bold)),
            if (model.alamat.isNotEmpty)
              pw.Center(child: pw.Text(model.alamat, style: regular)),
            if (model.telpon.isNotEmpty)
              pw.Center(child: pw.Text(model.telpon, style: regular)),
            pw.SizedBox(height: 3),
            pw.Text(divider, style: regular, maxLines: 1),
            pw.SizedBox(height: 2),
            pw.Center(child: pw.Text('BUKTI TRANSAKSI', style: bold)),
            pw.Center(child: pw.Text(model.jenis, style: bold)),
            pw.SizedBox(height: 4),
            kv('Waktu', model.waktu),
            kv('No. Transaksi', model.noTransaksi),
            kv('No. Rekening', '${model.noRekening}'),
            kv('Nama', model.nama),
            kv('Saldo Awal', 'Rp ${fmtRp(model.saldoAwal)}'),
            kv('Jumlah', 'Rp ${fmtRp(model.jumlah)}'),
            kv('Biaya ADM', 'Rp ${fmtRp(model.biayaAdm)}'),
            kv('Saldo Akhir', 'Rp ${fmtRp(model.saldoAkhir)}'),
            pw.SizedBox(height: 4),
            pw.Text('Petugas/teller : ${model.teller}', style: regular),
            pw.SizedBox(height: 6),
            pw.Center(child: pw.Text('TERIMA KASIH', style: bold)),
          ],
        );
      },
    ),
  );

  return doc.save();
}
