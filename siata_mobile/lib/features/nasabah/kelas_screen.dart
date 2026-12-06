import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_table_view.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'nasabah_service.dart';

class KelasScreen extends ConsumerStatefulWidget {
  const KelasScreen({super.key});

  @override
  ConsumerState<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends ConsumerState<KelasScreen> {
  int? _selectedIndex;

  Future<void> _openEditor([KelasRow? existing]) async {
    final value = await showDialog<String>(
      context: context,
      builder: (BuildContext _) => _KelasEditorDialog(
        initialValue: existing?.kelas ?? '',
        title: existing == null ? 'Tambah Kelas' : 'Edit Kelas',
      ),
    );
    if (value == null || value.isEmpty) return;
    final svc = ref.read(nasabahServiceProvider);
    if (existing == null) {
      await svc.tambahKelas(value);
    } else {
      await svc.editKelas(existing.kode, value);
    }
  }

  Future<void> _hapus(KelasRow row) async {
    final ok = await showConfirm(
      context,
      'Hapus',
      'Yakin hapus data kelas ${row.kelas} ?',
    );
    if (!ok) return;
    await ref.read(nasabahServiceProvider).hapusKelas(row.kode);
    if (mounted) setState(() => _selectedIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final rows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final selected =
        _selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < rows.length
        ? rows[_selectedIndex!]
        : null;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Kelas'),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: DataTableView<KelasRow>(
              selectedIndex: _selectedIndex,
              onRowTap: (KelasRow _, int i) =>
                  setState(() => _selectedIndex = i),
              columns: <TableColumn<KelasRow>>[
                TableColumn<KelasRow>(
                  label: 'KODE',
                  text: (KelasRow r) => r.kode.toString(),
                  compare: (KelasRow r) => r.kode,
                  flex: 1,
                ),
                TableColumn<KelasRow>(
                  label: 'KELAS',
                  text: (KelasRow r) => r.kelas,
                  flex: 3,
                ),
              ],
              rows: rows,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: LvButton(
                      caption: 'Tambah',
                      height: 38,
                      onPressed: () => _openEditor(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: LvButton(
                      caption: 'Edit',
                      height: 38,
                      onPressed: selected == null
                          ? null
                          : () => _openEditor(selected),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: LvButton(
                      caption: 'Hapus',
                      height: 38,
                      onPressed: selected == null
                          ? null
                          : () => _hapus(selected),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: LvButton(
                      caption: 'Close',
                      height: 38,
                      onPressed: () => context.pop(),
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
}

class _KelasEditorDialog extends StatefulWidget {
  const _KelasEditorDialog({required this.initialValue, required this.title});

  final String initialValue;
  final String title;

  @override
  State<_KelasEditorDialog> createState() => _KelasEditorDialogState();
}

class _KelasEditorDialogState extends State<_KelasEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: EnterSubmitShortcut(
        onEnter: _submit,
        child: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama Kelas'),
          onSubmitted: (String _) => _submit(),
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
