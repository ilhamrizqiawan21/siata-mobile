import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'nasabah_form.dart';
import 'excel_io.dart';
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

  Future<void> _hapus(List<NasabahRow> rows) async {
    final row = _selectedRow(rows);
    if (row == null) return;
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
    final colors = SiataColors.of(context);
    final rows = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    final totalSaldo = rows.fold<int>(0, (int a, NasabahRow r) => a + r.saldo);
    final selected = _selectedRow(rows);

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Data Nasabah'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(6),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                _btn('Tambah', Icons.add, () => _openForm()),
                _btn(
                  'Edit',
                  Icons.edit,
                  selected == null ? null : () => _openForm(selected),
                ),
                _btn(
                  'Hapus',
                  Icons.delete,
                  selected == null ? null : () => _hapus(rows),
                ),
                _btn('Cari', Icons.search, () => _cari(rows)),
                _btn('Kelas', Icons.class_, () => context.push('/kelas')),
                _btn(
                  'Print',
                  Icons.print,
                  () => showInfo(
                    context,
                    'Print',
                    'Cetak identitas tersedia di fase F8.',
                  ),
                ),
                _btn('Repair', Icons.build, () async {
                  await ref.read(nasabahServiceProvider).repairSaldo();
                  if (context.mounted) {
                    await showInfo(
                      context,
                      'Repair',
                      'Saldo telah diperbaiki!',
                    );
                  }
                }),
                _btn('Excel', Icons.table_view, () => _showExcelMenu(context)),
              ],
            ),
          ),
          Expanded(
            child: DataTableView<NasabahRow>(
              selectedIndex: _selectedIndex,
              onRowTap: (NasabahRow _, int i) =>
                  setState(() => _selectedIndex = i),
              columns: <TableColumn<NasabahRow>>[
                TableColumn<NasabahRow>(
                  label: 'NOMOR',
                  text: (NasabahRow r) => r.nomor.toString(),
                  compare: (NasabahRow r) => r.nomor,
                  flex: 2,
                ),
                TableColumn<NasabahRow>(
                  label: 'NAMA',
                  text: (NasabahRow r) => r.nama,
                  flex: 4,
                ),
                TableColumn<NasabahRow>(
                  label: 'KELAS',
                  text: (NasabahRow r) => r.kelas,
                  flex: 2,
                ),
                TableColumn<NasabahRow>(
                  label: 'ALAMAT',
                  text: (NasabahRow r) => r.alamat,
                  flex: 3,
                ),
                TableColumn<NasabahRow>(
                  label: 'SALDO',
                  text: (NasabahRow r) => fmtRp(r.saldo),
                  compare: (NasabahRow r) => r.saldo,
                  alignRight: true,
                  flex: 3,
                ),
              ],
              rows: rows,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _navBtn('|<', () => _moveSelection(rows, 0)),
                const SizedBox(width: 6),
                _navBtn(
                  '<',
                  () => _moveSelection(rows, (_selectedIndex ?? 0) - 1),
                ),
                const SizedBox(width: 6),
                _navBtn(
                  '>',
                  () => _moveSelection(rows, (_selectedIndex ?? -1) + 1),
                ),
                const SizedBox(width: 6),
                _navBtn('>|', () => _moveSelection(rows, rows.length - 1)),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              height: 36,
              decoration: BoxDecoration(gradient: colors.gradient()),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Jumlah Nasabah ${rows.length}',
                    style: TextStyle(
                      color: colors.foreColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Total Saldo Rp. ${fmtRp(totalSaldo)}',
                    style: TextStyle(
                      color: colors.foreColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(String label, IconData icon, VoidCallback? onPressed) {
    return SizedBox(
      width: 96,
      child: LvButton(
        caption: label,
        icon: icon,
        height: 36,
        fontSize: 12,
        onPressed: onPressed,
      ),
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
                leading: const Icon(Icons.file_upload),
                title: const Text('Import Excel'),
                onTap: () => Navigator.of(sheetContext).pop('import'),
              ),
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('Ekspor Excel'),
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

  Widget _navBtn(String label, VoidCallback onPressed) {
    return SizedBox(
      width: 48,
      child: LvButton(
        caption: label,
        height: 32,
        fontSize: 13,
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
        TextButton(onPressed: _submit, child: const Text('OK')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
