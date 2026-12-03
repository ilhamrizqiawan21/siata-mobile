import 'package:intl/intl.dart';

final DateFormat _longDateFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');

/// Formats [date] as Indonesian long date, e.g. `Senin, 03 Desember 2026`.
String fmtTglPanjang(DateTime date) => _longDateFormat.format(date);

/// Converts a VB6 date pattern (`dd/mm/yyyy`, `dd/mm/yy`, `dd-mm-yyyy`, `dd-mm-yy`)
/// into an `intl` `DateFormat` pattern.
String vbToIntlPattern(String vbPattern) {
  switch (vbPattern.trim()) {
    case 'dd/mm/yyyy':
      return 'dd/MM/yyyy';
    case 'dd/mm/yy':
      return 'dd/MM/yy';
    case 'dd-mm-yyyy':
      return 'dd-MM-yyyy';
    case 'dd-mm-yy':
      return 'dd-MM-yy';
    default:
      return 'dd/MM/yyyy';
  }
}

/// Formats [date] using a VB6 date pattern.
String fmtTgl(DateTime date, String vbPattern) {
  return DateFormat(vbToIntlPattern(vbPattern), 'id_ID').format(date);
}

/// Converts [date] to ISO `yyyy-MM-dd` string for SQLite storage.
String toIsoDate(DateTime date) => _isoDateFormat.format(date);

/// Parses an ISO `yyyy-MM-dd` string from SQLite into a [DateTime].
DateTime fromIsoDate(String iso) => DateTime.parse(iso);
