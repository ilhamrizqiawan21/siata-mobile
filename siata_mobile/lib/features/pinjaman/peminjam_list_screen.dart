import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'peminjam_form.dart';
import 'pinjaman_service.dart';

const List<String> _filterOptions = <String>['Semua', 'Lunas', 'Belum Lunas'];

class PeminjamListScreen extends ConsumerStatefulWidget {
  const PeminjamListScreen({super.key});

  @override
  ConsumerState<PeminjamListScreen> createState() => _PeminjamListScreenState();
}

class _PeminjamListScreenState extends ConsumerState<PeminjamListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = _filterOptions.first;
  String _query = '';
  int? _selectedNomor;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PeminjamRow> _filtered(List<PeminjamRow> all) {
    final q = _query.trim().toUpperCase();
    return all.where((PeminjamRow r) {
      if (_filter == 'Lunas' && r.sisa != 0) return false;
      if (_filter == 'Belum Lunas' && r.sisa == 0) return false;
      if (q.isNotEmpty && !r.nama.toUpperCase().startsWith(q)) return false;
      return true;
    }).toList();
  }

  PeminjamRow? _selectedRow(List<PeminjamRow> rows) {
    final n = _selectedNomor;
    if (n == null) return null;
    for (final r in rows) {
      if (r.nomor == n) return r;
    }
    return null;
  }

  Future<void> _openForm([PeminjamRow? existing]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext _) => PeminjamFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _hapus(PeminjamRow selected) async {
    final svc = ref.read(peminjamServiceProvider);
    final check = await svc.checkCanHapus(selected.nomor);
    if (!mounted) return;
    if (check is Err<void>) {
      await showError(context, check.judul, check.pesan);
      return;
    }
    final ok = await showConfirm(
      context,
      'Hapus data',
      'Apakah data ${selected.nama} akan dihapus?\nData Pinjaman dan Pembayaran akan ikut terhapus',
    );
    if (!ok || !mounted) return;
    final res = await svc.hapus(selected.nomor);
    if (!mounted) return;
    if (res is Err<void>) {
      await showError(context, res.judul, res.pesan);
      return;
    }
    setState(() => _selectedNomor = null);
  }

  void _refresh() {
    _searchController.clear();
    setState(() {
      _filter = _filterOptions.first;
      _query = '';
      _selectedNomor = null;
    });
  }

  Widget _actionBtn(String label, IconData icon, VoidCallback? onPressed) {
    return SizedBox(
      width: 108,
      child: LvButton(
        caption: label,
        icon: icon,
        height: 36,
        fontSize: 12,
        onPressed: onPressed,
      ),
    );
  }

  Widget _totalCol(String label, int value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          color: const Color(0xFFC0FFC0),
          alignment: Alignment.centerRight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              fmtRp(value),
              style: const TextStyle(
                color: Color(0xFFFF0000),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final allRows = ref.watch(peminjamListProvider).value ?? <PeminjamRow>[];
    final rows = _filtered(allRows);
    final selected = _selectedRow(rows);
    final selectedIndex = selected == null
        ? null
        : rows.indexWhere((PeminjamRow r) => r.nomor == selected.nomor);

    final sumTotal = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.total);
    final sumBayar = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.bayar);
    final sumSisa = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.sisa);

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Data Peminjam'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Transaksi Pinjaman',
            icon: const Icon(Icons.request_quote),
            onPressed: () => context.push('/pinjaman'),
          ),
          IconButton(
            tooltip: 'Pembayaran',
            icon: const Icon(Icons.payments),
            onPressed: () => context.push('/bayar'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black, fontSize: 13),
                    cursorColor: Colors.black,
                    textInputAction: TextInputAction.search,
                    onChanged: (String v) => setState(() => _query = v),
                    onSubmitted: (String v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Cari Nama ...',
                      hintStyle: const TextStyle(color: Colors.black54),
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFFFFFC0),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Search',
                        icon: const Icon(Icons.search, color: Colors.black),
                        onPressed: () =>
                            setState(() => _query = _searchController.text),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _filter,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Tampilkan',
                      labelStyle: TextStyle(color: Colors.black87),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: <DropdownMenuItem<String>>[
                      for (final opt in _filterOptions)
                        DropdownMenuItem<String>(value: opt, child: Text(opt)),
                    ],
                    onChanged: (String? v) {
                      if (v != null) setState(() => _filter = v);
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                _actionBtn('Tambah', Icons.add, () => _openForm()),
                _actionBtn(
                  'Edit',
                  Icons.edit,
                  selected == null ? null : () => _openForm(selected),
                ),
                _actionBtn(
                  'Hapus',
                  Icons.delete,
                  selected == null ? null : () => _hapus(selected),
                ),
                _actionBtn('Refresh', Icons.refresh, _refresh),
                _actionBtn(
                  'Ekspor',
                  Icons.table_view,
                  () => showInfo(
                    context,
                    'Ekspor',
                    'Ekspor Excel tersedia di fase F9.',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DataTableView<PeminjamRow>(
              selectedIndex: selectedIndex,
              onRowTap: (PeminjamRow row, int _) =>
                  setState(() => _selectedNomor = row.nomor),
              columns: <TableColumn<PeminjamRow>>[
                TableColumn<PeminjamRow>(
                  label: 'NOMOR',
                  text: (PeminjamRow r) => r.nomor.toString(),
                  compare: (PeminjamRow r) => r.nomor,
                  flex: 2,
                  minWidth: tableColMinWidth(
                    context,
                    'NOMOR',
                    rows.map((PeminjamRow r) => r.nomor.toString()),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'NAMA',
                  text: (PeminjamRow r) => r.nama,
                  flex: 4,
                  minWidth: tableColMinWidth(
                    context,
                    'NAMA',
                    rows.map((PeminjamRow r) => r.nama),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'JABATAN',
                  text: (PeminjamRow r) => r.jabatan,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'JABATAN',
                    rows.map((PeminjamRow r) => r.jabatan),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'ALAMAT',
                  text: (PeminjamRow r) => r.alamat,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'ALAMAT',
                    rows.map((PeminjamRow r) => r.alamat),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'NOHP',
                  text: (PeminjamRow r) => r.nohp,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'NOHP',
                    rows.map((PeminjamRow r) => r.nohp),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'TOTAL',
                  text: (PeminjamRow r) => fmtRp(r.total),
                  compare: (PeminjamRow r) => r.total,
                  alignRight: true,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'TOTAL',
                    rows.map((PeminjamRow r) => fmtRp(r.total)),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'BAYAR',
                  text: (PeminjamRow r) => fmtRp(r.bayar),
                  compare: (PeminjamRow r) => r.bayar,
                  alignRight: true,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'BAYAR',
                    rows.map((PeminjamRow r) => fmtRp(r.bayar)),
                  ),
                ),
                TableColumn<PeminjamRow>(
                  label: 'SISA',
                  text: (PeminjamRow r) => fmtRp(r.sisa),
                  compare: (PeminjamRow r) => r.sisa,
                  alignRight: true,
                  flex: 3,
                  minWidth: tableColMinWidth(
                    context,
                    'SISA',
                    rows.map((PeminjamRow r) => fmtRp(r.sisa)),
                  ),
                ),
              ],
              rows: rows,
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              color: const Color(0xFFE0E0E0),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: <Widget>[
                  Expanded(child: _totalCol('TOTAL', sumTotal)),
                  const SizedBox(width: 6),
                  Expanded(child: _totalCol('BAYAR', sumBayar)),
                  const SizedBox(width: 6),
                  Expanded(child: _totalCol('SISA', sumSisa)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
