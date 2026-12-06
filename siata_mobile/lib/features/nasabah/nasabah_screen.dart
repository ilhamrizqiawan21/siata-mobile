import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'excel_io.dart';
import 'nasabah_form.dart';
import 'nasabah_service.dart';

class NasabahScreen extends ConsumerStatefulWidget {
  const NasabahScreen({super.key});

  @override
  ConsumerState<NasabahScreen> createState() => _NasabahScreenState();
}

class _NasabahScreenState extends ConsumerState<NasabahScreen> {
  int? _selectedIndex;

  Future<void> _openForm([NasabahRow? existing]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext _) => NasabahFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _hapusRow(NasabahRow row) async {
    final ok1 = await showConfirm(
      context,
      'WARNING!',
      'Semua data Setoran Tabungan dari ${row.nama} akan dihapus! Anda yakin ingin menghapusnya? ',
    );
    if (!ok1 || !mounted) return;
    final ok2 = await showConfirm(
      context,
      'WARNING!',
      'Data ${row.nama} akan dihapus, dan tidak bisa dikembalikan!',
    );
    if (!ok2 || !mounted) return;
    await ref.read(nasabahServiceProvider).hapusBerantai(row.nomor);
    if (!mounted) return;
    setState(() => _selectedIndex = null);
    await showInfo(
      context,
      'Hapus Data',
      '${row.nama} telah dihapus permanen!',
    );
  }

  Future<void> _cari(List<NasabahRow> rows) async {
    final q = await showDialog<String>(
      context: context,
      builder: (BuildContext _) => const _SearchDialog(),
    );
    if (q == null || q.trim().isEmpty || !mounted) return;
    final res = await ref.read(nasabahServiceProvider).cariByNama(q);
    if (!mounted) return;
    switch (res) {
      case Err<NasabahRow>(:final judul, :final pesan):
        await showError(context, judul, pesan);
      case Ok<NasabahRow>(:final value):
        final idx = rows.indexWhere((NasabahRow r) => r.nomor == value.nomor);
        if (idx >= 0) setState(() => _selectedIndex = idx);
    }
  }

  Future<void> _showDetail(NasabahRow row) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        final tokens = SiataTokens.of(ctx);
        return AlertDialog(
          title: Text(
            'Detail Nasabah',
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
                    'Nomor rekening ${row.nomor}',
                    style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  SiataBalanceCard(
                    label: 'Saldo tabungan',
                    value: 'Rp ${fmtRp(row.saldo)}',
                    subtitle: row.kelas.isEmpty ? null : 'Kelas ${row.kelas}',
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  Text(
                    'Alamat',
                    style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    row.alamat.isEmpty ? '-' : row.alamat,
                    style: SiataTypography.sm.copyWith(color: tokens.text),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            SiataButton(
              label: 'Transaksi',
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/tabungan');
              },
            ),
            SiataButton(
              label: 'Print',
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/cetak/buku?nomor=${row.nomor}');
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

  NasabahRow? _selectedRow(List<NasabahRow> rows) {
    final i = _selectedIndex;
    if (i == null || i < 0 || i >= rows.length) return null;
    return rows[i];
  }

  void _moveSelection(List<NasabahRow> rows, int target) {
    if (rows.isEmpty) return;
    final clamped = target.clamp(0, rows.length - 1);
    setState(() => _selectedIndex = clamped);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final rows = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    final totalSaldo = rows.fold<int>(0, (int a, NasabahRow r) => a + r.saldo);
    final selected = _selectedRow(rows);

    return AppScaffold(
      title: 'Data Nasabah',
      subtitle: 'Operasional / Nasabah',
      actions: <Widget>[
        if (selected != null)
          IconButton(
            tooltip: 'Detail Nasabah',
            icon: Icon(Icons.info_outline_rounded, color: tokens.primary),
            onPressed: () => _showDetail(selected),
          ),
      ],
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final toolbar = Padding(
              padding: const EdgeInsets.fromLTRB(
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s2,
              ),
              child: SiataSectionCard(
                padding: const EdgeInsets.all(SiataSpacing.s2),
                child: Wrap(
                  spacing: SiataSpacing.s2,
                  runSpacing: SiataSpacing.s2,
                  children: <Widget>[
                    _btn('Tambah', Icons.add_rounded, () => _openForm()),
                    _btn(
                      'Edit',
                      Icons.edit_outlined,
                      selected == null ? null : () => _openForm(selected),
                    ),
                    _btn(
                      'Hapus',
                      Icons.delete_outline_rounded,
                      selected == null ? null : () => _hapusRow(selected),
                      destructive: true,
                    ),
                    _btn('Cari', Icons.search_rounded, () => _cari(rows)),
                    _btn(
                      'Kelas',
                      Icons.class_outlined,
                      () => context.push('/kelas'),
                    ),
                    _btn(
                      'Print',
                      Icons.print_outlined,
                      () => context.push('/cetak/master'),
                    ),
                    _btn('Repair', Icons.build_outlined, () async {
                      await ref.read(nasabahServiceProvider).repairSaldo();
                      if (context.mounted) {
                        await showInfo(
                          context,
                          'Repair',
                          'Saldo telah diperbaiki!',
                        );
                      }
                    }),
                    _btn(
                      'Excel',
                      Icons.table_view_outlined,
                      () => _showExcelMenu(context),
                    ),
                  ],
                ),
              ),
            );
            final tableContent = rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(SiataSpacing.s4),
                    child: Center(
                      child: SiataStateView(
                        kind: SiataEmptyKind.empty,
                        title: 'Belum ada nasabah.',
                        actionLabel: 'Tambah Nasabah',
                        onAction: () => _openForm(),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SiataSpacing.s3,
                    ),
                    child: SiataDenseTable<NasabahRow>(
                      selectedIndex: _selectedIndex,
                      onRowTap: (NasabahRow _, int i) =>
                          setState(() => _selectedIndex = i),
                      columns: <SiataTableColumn<NasabahRow>>[
                        SiataTableColumn<NasabahRow>(
                          label: 'NOMOR',
                          text: (NasabahRow r) => r.nomor.toString(),
                          flex: 2,
                          minWidth: 64,
                        ),
                        SiataTableColumn<NasabahRow>(
                          label: 'NAMA',
                          text: (NasabahRow r) => r.nama,
                          flex: 4,
                          minWidth: 112,
                        ),
                        SiataTableColumn<NasabahRow>(
                          label: 'KELAS',
                          text: (NasabahRow r) => r.kelas,
                          flex: 2,
                          minWidth: 60,
                        ),
                        SiataTableColumn<NasabahRow>(
                          label: 'ALAMAT',
                          text: (NasabahRow r) => r.alamat,
                          flex: 3,
                          minWidth: 96,
                        ),
                        SiataTableColumn<NasabahRow>(
                          label: 'SALDO',
                          text: (NasabahRow r) => fmtRp(r.saldo),
                          numeric: true,
                          flex: 3,
                          minWidth: 92,
                        ),
                      ],
                      rows: rows,
                    ),
                  );
            final navBar = Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SiataSpacing.s3,
                vertical: SiataSpacing.s2,
              ),
              child: Wrap(
                spacing: SiataSpacing.s2,
                runSpacing: SiataSpacing.s2,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  _navBtn('|<', 'Pertama', () => _moveSelection(rows, 0)),
                  _navBtn(
                    '<',
                    'Sebelumnya',
                    () => _moveSelection(rows, (_selectedIndex ?? 0) - 1),
                  ),
                  _navBtn(
                    '>',
                    'Berikutnya',
                    () => _moveSelection(rows, (_selectedIndex ?? -1) + 1),
                  ),
                  _navBtn(
                    '>|',
                    'Terakhir',
                    () => _moveSelection(rows, rows.length - 1),
                  ),
                ],
              ),
            );
            final footer = Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: tokens.card,
                border: Border(top: BorderSide(color: tokens.border)),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: SiataSpacing.s4,
                vertical: SiataSpacing.s2 + 2,
              ),
              child: Wrap(
                spacing: SiataSpacing.s4,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'Jumlah Nasabah ${rows.length}',
                    style: SiataTypography.xs.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w700,
                      fontFeatures: SiataTypography.tabularFeatures,
                    ),
                  ),
                  Text(
                    'Total Saldo Rp. ${fmtRp(totalSaldo)}',
                    style: SiataTypography.xs.copyWith(
                      color: tokens.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: SiataTypography.tabularFeatures,
                    ),
                  ),
                ],
              ),
            );

            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            final compact = box.maxHeight < 600 * scale;
            if (compact) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[toolbar, tableContent, navBar, footer],
                ),
              );
            }
            return Column(
              children: <Widget>[
                toolbar,
                Expanded(child: tableContent),
                navBar,
                footer,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _btn(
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

  Future<void> _showExcelMenu(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.file_upload_outlined),
                title: const Text('Import Excel'),
                subtitle: const Text('Kolom NOMOR, NAMA, KELAS, ALAMAT, SALDO'),
                onTap: () => Navigator.of(sheetContext).pop('import'),
              ),
              ListTile(
                leading: const Icon(Icons.file_download_outlined),
                title: const Text('Ekspor Excel'),
                subtitle: const Text('Sheet Rekap Saldo (.xlsx)'),
                onTap: () => Navigator.of(sheetContext).pop('export'),
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted || choice == null) return;
    final excel = ref.read(excelServiceProvider);
    if (choice == 'import') {
      final res = await excel.pickAndImportNasabah();
      if (!context.mounted || res == null) return;
      switch (res) {
        case Err<ImportNasabahResult>(:final judul, :final pesan):
          await showError(context, judul, pesan);
        case Ok<ImportNasabahResult>():
          await showInfo(context, 'Import', 'Berhasil');
      }
    } else if (choice == 'export') {
      await excel.shareNasabahExcel();
    }
  }

  Widget _navBtn(String label, String tooltip, VoidCallback onPressed) {
    return Tooltip(
      message: tooltip,
      child: SiataButton(
        label: label,
        variant: SiataButtonVariant.secondary,
        minHeight: 36,
        onPressed: onPressed,
      ),
    );
  }
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog();

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pencarian'),
      content: EnterSubmitShortcut(
        onEnter: _submit,
        child: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Cari nama nasabah'),
          onSubmitted: (String value) => Navigator.of(context).pop(value),
        ),
      ),
      actions: <Widget>[
        SiataButton(
          label: 'Cancel',
          variant: SiataButtonVariant.secondary,
          minHeight: SiataSizes.compactButtonHeight,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SiataButton(
          label: 'OK',
          minHeight: SiataSizes.compactButtonHeight,
          onPressed: _submit,
        ),
      ],
    );
  }
}
