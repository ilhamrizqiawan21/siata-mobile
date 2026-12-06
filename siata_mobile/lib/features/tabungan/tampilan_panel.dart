import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/siata_button.dart';
import 'transaksi_service.dart';

const List<Color> _palette = <Color>[
  Color(0xFF000000),
  Color(0xFF0F0F0F),
  Color(0xFF404040),
  Color(0xFF808080),
  Color(0xFFC0C0C0),
  Color(0xFFE0E0E0),
  Color(0xFFFFFFFF),
  Color(0xFF8000FF),
  Color(0xFF4B0082),
  Color(0xFF0000C0),
  Color(0xFF0066CC),
  Color(0xFF30DAF8),
  Color(0xFF008080),
  Color(0xFF008000),
  Color(0xFF00FF00),
  Color(0xFFFFFF80),
  Color(0xFFFFFF00),
  Color(0xFFFF8000),
  Color(0xFFC00000),
  Color(0xFFFF0080),
];

/// Opens [TampilanPanel] as a modal dialog.
Future<void> showTampilanPanel(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext _) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
        child: const TampilanPanel(),
      ),
    ),
  );
}

/// Display & animation configuration panel (`FRAANIMASI` in `FRMTRANSAKSI`).
class TampilanPanel extends ConsumerWidget {
  const TampilanPanel({super.key});

  static const List<(int, String)> _directions = <(int, String)>[
    (0, 'L2R'),
    (1, 'R2L'),
    (2, 'T2B'),
    (3, 'B2T'),
  ];

  static const List<(int, String)> _animations = <(int, String)>[
    (0, 'None'),
    (1, 'Animasi 1'),
    (2, 'Animasi 2'),
    (3, 'Animasi 3'),
  ];

  Future<void> _pickColor(
    BuildContext context,
    WidgetRef ref,
    String title,
    Color current,
    Future<void> Function(int argb) onApply,
  ) async {
    final chosen = await showDialog<Color>(
      context: context,
      builder: (BuildContext _) =>
          _ColorPickerDialog(title: title, initial: current),
    );
    if (chosen != null) {
      await onApply(chosen.toARGB32());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = SiataColors.of(context);
    final animasi = ref.watch(settingRowProvider).value?.animasi ?? 3;
    final svc = ref.read(transaksiServiceProvider);

    final tokens = SiataTokens.of(context);
    return Material(
      color: tokens.bg,
      borderRadius: BorderRadius.circular(SiataRadius.dialog),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SiataSpacing.s4,
              vertical: SiataSpacing.s3,
            ),
            decoration: BoxDecoration(
              color: tokens.card,
              border: Border(bottom: BorderSide(color: tokens.border)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Setting Tampilan',
                        style: SiataTypography.lg.copyWith(color: tokens.text),
                      ),
                      Text(
                        'DISPLAY',
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _section(
                    title: 'Warna',
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _ColorTile(
                                label: 'Warna 1',
                                color: colors.bgColor,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Warna 1',
                                  colors.bgColor,
                                  (int c) => svc.updateTampilan(bgColor: c),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ColorTile(
                                label: 'Warna 2',
                                color: colors.graColor,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Warna 2',
                                  colors.graColor,
                                  (int c) => svc.updateTampilan(graColor: c),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _ColorTile(
                                label: 'Huruf',
                                color: colors.foreColor,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Huruf',
                                  colors.foreColor,
                                  (int c) => svc.updateTampilan(foreColor: c),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ColorTile(
                                label: 'Background',
                                color: colors.formColor,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Background',
                                  colors.formColor,
                                  (int c) => svc.updateTampilan(formColor: c),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final (mode, label) in _directions)
                              SizedBox(
                                width: 88,
                                child: SiataButton(
                                  label: label,
                                  variant: SiataButtonVariant.secondary,
                                  minHeight: 36,
                                  onPressed: colors.graMode == mode
                                      ? null
                                      : () => svc.updateTampilan(graMode: mode),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _section(
                    title: 'Warna Tabel',
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _ColorTile(
                                label: 'Warna 1',
                                color: colors.tabWarna1,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Warna Tabel 1',
                                  colors.tabWarna1,
                                  (int c) => svc.updateTampilan(tabWarna1: c),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ColorTile(
                                label: 'Warna 2',
                                color: colors.tabWarna2,
                                onTap: () => _pickColor(
                                  context,
                                  ref,
                                  'Warna Tabel 2',
                                  colors.tabWarna2,
                                  (int c) => svc.updateTampilan(tabWarna2: c),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _ColorTile(
                          label: 'Warna Huruf',
                          color: colors.tabHuruf,
                          onTap: () => _pickColor(
                            context,
                            ref,
                            'Warna Huruf Tabel',
                            colors.tabHuruf,
                            (int c) => svc.updateTampilan(tabHuruf: c),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          color: colors.tabWarna1,
                          alignment: Alignment.center,
                          child: Text(
                            'Test',
                            style: TextStyle(color: colors.tabHuruf),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          color: colors.tabWarna2,
                          alignment: Alignment.center,
                          child: Text(
                            'Test',
                            style: TextStyle(color: colors.tabHuruf),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _section(
                    title: 'Animasi Teks',
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final (value, label) in _animations)
                          InkWell(
                            onTap: () => svc.updateTampilan(animasi: value),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    animasi == value
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    size: 20,
                                    color: animasi == value
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.black54,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    label,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: SiataButton(
                label: 'Close',
                variant: SiataButtonVariant.secondary,
                minHeight: SiataSizes.compactButtonHeight,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.black26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black, fontSize: 12),
            ),
          ),
          Container(
            width: 44,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.black54),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.title, required this.initial});

  final String title;
  final Color initial;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late int _r = (widget.initial.r * 255).round();
  late int _g = (widget.initial.g * 255).round();
  late int _b = (widget.initial.b * 255).round();

  Color get _current => Color.fromARGB(255, _r, _g, _b);

  void _selectColor(Color c) {
    setState(() {
      _r = (c.r * 255).round();
      _g = (c.g * 255).round();
      _b = (c.b * 255).round();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 36,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _current,
                border: Border.all(color: Colors.black54),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final c in _palette)
                  GestureDetector(
                    onTap: () => _selectColor(c),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c,
                        border: Border.all(
                          color: _current.toARGB32() == c.toARGB32()
                              ? Colors.blueAccent
                              : Colors.black45,
                          width: _current.toARGB32() == c.toARGB32() ? 2.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _slider('R', _r, Colors.red, (int v) => setState(() => _r = v)),
            _slider('G', _g, Colors.green, (int v) => setState(() => _g = v)),
            _slider('B', _b, Colors.blue, (int v) => setState(() => _b = v)),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(_current),
          child: const Text('OK'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _slider(
    String label,
    int value,
    Color active,
    ValueChanged<int> onChanged,
  ) {
    return Row(
      children: <Widget>[
        SizedBox(width: 18, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            activeColor: active,
            onChanged: (double v) => onChanged(v.round()),
          ),
        ),
        SizedBox(width: 32, child: Text('$value', textAlign: TextAlign.right)),
      ],
    );
  }
}
