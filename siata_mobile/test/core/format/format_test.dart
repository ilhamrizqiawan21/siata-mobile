import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:siata_mobile/core/format/dates.dart';
import 'package:siata_mobile/core/format/money.dart';
import 'package:siata_mobile/core/format/terbilang.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('money format', () {
    test('fmtRp formats 0, positive, and negative integers', () {
      expect(fmtRp(0), '0');
      expect(fmtRp(1250000), '1.250.000');
      expect(fmtRp(-5000), '-5.000');
    });

    test('fmtAngka supports #,##0 and #,##0.00', () {
      expect(fmtAngka(1250000, '#,##0'), '1.250.000');
      expect(fmtAngka(1250000, '#,##0.00'), '1.250.000,00');
    });

    test('parseRp parses formatted and negative strings', () {
      expect(parseRp('1.250.000'), 1250000);
      expect(parseRp('-5.000'), -5000);
      expect(parseRp('Rp 1.250.000'), 1250000);
      expect(parseRp('0'), 0);
    });
  });

  group('dates format', () {
    test('vbToIntlPattern converts all 4 VB patterns', () {
      expect(vbToIntlPattern('dd/mm/yyyy'), 'dd/MM/yyyy');
      expect(vbToIntlPattern('dd/mm/yy'), 'dd/MM/yy');
      expect(vbToIntlPattern('dd-mm-yyyy'), 'dd-MM-yyyy');
      expect(vbToIntlPattern('dd-mm-yy'), 'dd-MM-yy');
    });

    test('fmtTgl and fmtTglPanjang format Indonesian dates', () {
      final date = DateTime(2026, 12, 3);
      expect(fmtTgl(date, 'dd/mm/yyyy'), '03/12/2026');
      expect(fmtTgl(date, 'dd-mm-yy'), '03-12-26');
      expect(fmtTglPanjang(date), 'Kamis, 03 Desember 2026');
    });

    test('toIsoDate and fromIsoDate round-trip', () {
      final date = DateTime(2026, 12, 3);
      expect(toIsoDate(date), '2026-12-03');
      expect(fromIsoDate('2026-12-03'), date);
    });
  });

  group('terbilangRupiah', () {
    test('converts all required numbers accurately', () {
      expect(terbilangRupiah(0), 'Nol RUPIAH');
      expect(terbilangRupiah(1), 'Satu RUPIAH');
      expect(terbilangRupiah(11), 'Sebelas RUPIAH');
      expect(terbilangRupiah(12), 'Dua Belas RUPIAH');
      expect(terbilangRupiah(20), 'Dua Puluh RUPIAH');
      expect(terbilangRupiah(100), 'Seratus RUPIAH');
      expect(terbilangRupiah(115), 'Seratus Lima Belas RUPIAH');
      expect(terbilangRupiah(1000), 'Seribu RUPIAH');
      expect(terbilangRupiah(1001), 'Seribu Satu RUPIAH');
      expect(terbilangRupiah(2500), 'Dua Ribu Lima Ratus RUPIAH');
      expect(
        terbilangRupiah(1250000),
        'Satu Juta Dua Ratus Lima Puluh Ribu RUPIAH',
      );
      expect(terbilangRupiah(1000000000), 'Satu Milyar RUPIAH');
    });

    test('returns Nilai terlalu besar when > 999999999999999', () {
      expect(terbilang(1000000000000000), 'Nilai terlalu besar');
    });
  });
}
