import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/excel_io.dart';
import 'peminjam_form.dart';
import 'pinjaman_service.dart';
import '../../core/widgets/upper_case_formatter.dart';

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

  Future<void> _showDetail(PeminjamRow row) async {
    final lunas = row.sisa == 0;
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        final tokens = SiataTokens.of(ctx);
        return AlertDialog(
          title: Text(
            'Detail Peminjam',
            style: SiataTypography.lg.copyWith(color: tokens.text),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    row.nama,
                    style: SiataTypography.xl.copyWith(color: tokens.text),
                  ),
                  Text(
                    '${row.nomor} · ${row.jabatan.isEmpty ? '-' : row.jabatan}',
                    style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                  ),
                  const SizedBox(height: SiataSpacing.s2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SiataStatusChip(
                      label: lunas ? 'LUNAS' : 'BELUM LUNAS',
                      tone: lunas
                          ? SiataStatusTone.success
                          : SiataStatusTone.warning,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  _detailRow(tokens, 'Alamat', row.alamat),
                  _detailRow(tokens, 'NOHP', row.nohp),
                  const Divider(),
                  _detailRow(tokens, 'Total', 'Rp ${fmtRp(row.total)}'),
                  _detailRow(tokens, 'Bayar', 'Rp ${fmtRp(row.bayar)}'),
                  _detailRow(tokens, 'Sisa', 'Rp ${fmtRp(row.sisa)}'),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            SiataButton(
              label: 'Pembayaran',
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/bayar');
              },
            ),
            SiataButton(
              label: 'Edit',
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                _openForm(row);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(SiataTokens tokens, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.right,
              style: SiataTypography.sm.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w600,
                fontFeatures: SiataTypography.tabularFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _refresh() {
    _searchController.clear();
    setState(() {
      _filter = _filterOptions.first;
      _query = '';
      _selectedNomor = null;
    });
  }

  Widget _actionBtn(
    String label,
    IconData icon,
    VoidCallback? onPressed, {
    bool destructive = false,
  }) {
    return SiataButton(
      label: label,
      icon: icon,
      variant: destructive
          ? SiataButtonVariant.destructive
          : SiataButtonVariant.secondary,
      minHeight: 38,
      onPressed: onPressed,
    );
  }

  Widget _totalCol(SiataTokens tokens, String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SiataSpacing.s2,
        vertical: SiataSpacing.s1 + 2,
      ),
      decoration: BoxDecoration(
        color: tokens.cardSubtle,
        borderRadius: BorderRadius.circular(SiataRadius.control),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SiataTypography.xs.copyWith(
              color: tokens.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              fmtRp(value),
              style: SiataTypography.sm.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w700,
                fontFeatures: SiataTypography.tabularFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final allRows = ref.watch(peminjamListProvider).value ?? <PeminjamRow>[];
    final rows = _filtered(allRows);
    final selected = _selectedRow(rows);
    final selectedIndex = selected == null
        ? null
        : rows.indexWhere((PeminjamRow r) => r.nomor == selected.nomor);

    final sumTotal = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.total);
    final sumBayar = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.bayar);
    final sumSisa = rows.fold<int>(0, (int a, PeminjamRow r) => a + r.sisa);

    return AppScaffold(
      title: 'Data Peminjam',
      subtitle: 'Operasional / Pinjaman',
      actions: <Widget>[
        if (selected != null)
          IconButton(
            tooltip: 'Detail Peminjam',
            icon: Icon(Icons.info_outline_rounded, color: tokens.primary),
            onPressed: () => _showDetail(selected),
          ),
        IconButton(
          tooltip: 'Transaksi Pinjaman',
          icon: const Icon(Icons.request_quote_outlined),
          onPressed: () => context.push('/pinjaman'),
        ),
        IconButton(
          tooltip: 'Pembayaran',
          icon: const Icon(Icons.payments_outlined),
          onPressed: () => context.push('/bayar'),
        ),
      ],
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final headerCard = Padding(
              padding: const EdgeInsets.fromLTRB(
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s2,
              ),
              child: SiataSectionCard(
                padding: const EdgeInsets.all(SiataSpacing.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchController,
                            inputFormatters: upperCaseInput,
                            style: SiataTypography.sm.copyWith(
                              color: tokens.text,
                            ),
                            textInputAction: TextInputAction.search,
                            onChanged: (String v) => setState(() => _query = v),
                            onSubmitted: (String v) =>
                                setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: 'Cari Nama ...',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              suffixIcon: IconButton(
                                tooltip: 'Search',
                                icon: Icon(
                                  Icons.search_rounded,
                                  color: tokens.textMuted,
                                ),
                                onPressed: () => setState(
                                  () => _query = _searchController.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            initialValue: _filter,
                            isExpanded: true,
                            style: SiataTypography.sm.copyWith(
                              color: tokens.text,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Tampilkan',
                              isDense: true,
                            ),
                            items: <DropdownMenuItem<String>>[
                              for (final opt in _filterOptions)
                                DropdownMenuItem<String>(
                                  value: opt,
                                  child: Text(opt),
                                ),
                            ],
                            onChanged: (String? v) {
                              if (v != null) setState(() => _filter = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s2),
                    Wrap(
                      spacing: SiataSpacing.s2,
                      runSpacing: SiataSpacing.s2,
                      children: <Widget>[
                        _actionBtn(
                          'Tambah',
                          Icons.add_rounded,
                          () => _openForm(),
                        ),
                        _actionBtn(
                          'Edit',
                          Icons.edit_outlined,
                          selected == null ? null : () => _openForm(selected),
                        ),
                        _actionBtn(
                          'Hapus',
                          Icons.delete_outline_rounded,
                          selected == null ? null : () => _hapus(selected),
                          destructive: true,
                        ),
                        _actionBtn('Refresh', Icons.refresh_rounded, _refresh),
                        _actionBtn(
                          'Ekspor',
                          Icons.table_view_outlined,
                          () => ref
                              .read(excelServiceProvider)
                              .sharePeminjamExcel(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
            final tableArea = rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(SiataSpacing.s4),
                    child: Center(
                      child: SiataStateView(
                        kind: _query.trim().isNotEmpty
                            ? SiataEmptyKind.emptySearch
                            : SiataEmptyKind.empty,
                        title: _query.trim().isNotEmpty
                            ? 'Tidak ada hasil untuk pencarian ini.'
                            : 'Belum ada peminjam.',
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SiataSpacing.s3,
                    ),
                    child: SiataDenseTable<PeminjamRow>(
                      selectedIndex: selectedIndex,
                      onRowTap: (PeminjamRow row, int _) =>
                          setState(() => _selectedNomor = row.nomor),
                      columns: <SiataTableColumn<PeminjamRow>>[
                        SiataTableColumn<PeminjamRow>(
                          label: 'NOMOR',
                          text: (PeminjamRow r) => r.nomor.toString(),
                          flex: 2,
                          minWidth: 64,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'NAMA',
                          text: (PeminjamRow r) => r.nama,
                          flex: 4,
                          minWidth: 112,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'JABATAN',
                          text: (PeminjamRow r) => r.jabatan,
                          flex: 3,
                          minWidth: 88,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'ALAMAT',
                          text: (PeminjamRow r) => r.alamat,
                          flex: 3,
                          minWidth: 96,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'NOHP',
                          text: (PeminjamRow r) => r.nohp,
                          flex: 3,
                          minWidth: 96,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'TOTAL',
                          text: (PeminjamRow r) => fmtRp(r.total),
                          numeric: true,
                          flex: 3,
                          minWidth: 88,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'BAYAR',
                          text: (PeminjamRow r) => fmtRp(r.bayar),
                          numeric: true,
                          flex: 3,
                          minWidth: 88,
                        ),
                        SiataTableColumn<PeminjamRow>(
                          label: 'SISA',
                          text: (PeminjamRow r) => fmtRp(r.sisa),
                          numeric: true,
                          flex: 3,
                          minWidth: 88,
                        ),
                      ],
                      rows: rows,
                    ),
                  );
            final footer = Container(
              decoration: BoxDecoration(
                color: tokens.card,
                border: Border(top: BorderSide(color: tokens.border)),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: SiataSpacing.s3,
                vertical: SiataSpacing.s2,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(child: _totalCol(tokens, 'TOTAL', sumTotal)),
                  const SizedBox(width: SiataSpacing.s2),
                  Expanded(child: _totalCol(tokens, 'BAYAR', sumBayar)),
                  const SizedBox(width: SiataSpacing.s2),
                  Expanded(child: _totalCol(tokens, 'SISA', sumSisa)),
                ],
              ),
            );
            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            if (box.maxHeight < 480 * scale) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[headerCard, tableArea, footer],
                ),
              );
            }
            return Column(
              children: <Widget>[
                headerCard,
                Expanded(child: tableArea),
                footer,
              ],
            );
          },
        ),
      ),
    );
  }
}
