import 'package:intl/intl.dart';

final NumberFormat _rpFormat = NumberFormat('#,##0', 'id_ID');
final NumberFormat _decimalFormat = NumberFormat('#,##0.00', 'id_ID');

/// Formats an integer rupiah amount with Indonesian thousand separators (e.g. `1.250.000`).
String fmtRp(int value) => _rpFormat.format(value);

/// Formats an integer using the configured `ANGKA` pattern (`#,##0` or `#,##0.00`).
String fmtAngka(int value, String pattern) {
  if (pattern == '#,##0.00') {
    return _decimalFormat.format(value);
  }
  return _rpFormat.format(value);
}

/// Parses a formatted rupiah string (ignoring thousand-separator dots, supporting `-`) to `int`.
int parseRp(String input) {
  final cleaned = input
      .replaceAll('Rp', '')
      .replaceAll('rp', '')
      .replaceAll('.', '')
      .replaceAll(' ', '')
      .trim();
  if (cleaned.isEmpty || cleaned == '-') {
    return 0;
  }
  return int.tryParse(cleaned) ?? 0;
}
