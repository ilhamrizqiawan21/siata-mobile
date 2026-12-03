import 'package:intl/intl.dart';

import '../../core/db/daos.dart';

final DateFormat _urutPrefixFormat = DateFormat('yyMM');

/// Generates the next `TRANSAKSI.URUT` (`yyMM` + 6-digit sequence).
/// Must be called inside the same database transaction as the insert.
Future<String> nextUrut(TransaksiDao dao, DateTime tanggal) async {
  final prefix = _urutPrefixFormat.format(tanggal);
  final last = await dao.lastUrutWithPrefix(prefix);
  if (last == null) {
    return '${prefix}000001';
  }
  final nextSeq = int.parse(last.substring(4)) + 1;
  return '$prefix${nextSeq.toString().padLeft(6, '0')}';
}
