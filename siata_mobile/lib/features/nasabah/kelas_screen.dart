import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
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
      'Hapus Kelas',
      'Yakin hapus data kelas ${row.kelas} ?',
    );
    if (!ok) return;
    await ref.read(nasabahServiceProvider).hapusKelas(row.kode);
    if (mounted) setState(() => _selectedIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final rows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final selected =
        _selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < rows.length
        ? rows[_selectedIndex!]
        : null;

    return AppScaffold(
      title: 'Kelas',
      subtitle: 'Operasional / Nasabah',
      maxBodyWidth: 680,
      body: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(SiataSpacing.s4),
              child: SiataDenseTable<KelasRow>(
                selectedIndex: _selectedIndex,
                onRowTap: (KelasRow _, int i) =>
                    setState(() => _selectedIndex = i),
                columns: <SiataTableColumn<KelasRow>>[
                  SiataTableColumn<KelasRow>(
                    label: 'KODE',
                    text: (KelasRow r) => r.kode.toString(),
                    flex: 1,
                    minWidth: 72,
                  ),
                  SiataTableColumn<KelasRow>(
                    label: 'KELAS',
                    text: (KelasRow r) => r.kelas,
                    flex: 3,
                    minWidth: 160,
                  ),
                ],
                rows: rows,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: tokens.card,
              border: Border(top: BorderSide(color: tokens.border)),
            ),
            padding: const EdgeInsets.all(SiataSpacing.s3),
            child: SafeArea(
              top: false,
              child: Wrap(
                spacing: SiataSpacing.s2,
                runSpacing: SiataSpacing.s2,
                children: <Widget>[
                  SiataButton(
                    label: 'Tambah',
                    icon: Icons.add_rounded,
                    minHeight: SiataSizes.compactButtonHeight,
                    onPressed: () => _openEditor(),
                  ),
                  SiataButton(
                    label: 'Edit',
                    variant: SiataButtonVariant.secondary,
                    minHeight: SiataSizes.compactButtonHeight,
                    onPressed: selected == null
                        ? null
                        : () => _openEditor(selected),
                  ),
                  SiataButton(
                    label: 'Hapus',
                    variant: SiataButtonVariant.destructive,
                    minHeight: SiataSizes.compactButtonHeight,
                    onPressed: selected == null ? null : () => _hapus(selected),
                  ),
                  SiataButton(
                    label: 'Close',
                    variant: SiataButtonVariant.ghost,
                    minHeight: SiataSizes.compactButtonHeight,
                    onPressed: () => context.pop(),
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
