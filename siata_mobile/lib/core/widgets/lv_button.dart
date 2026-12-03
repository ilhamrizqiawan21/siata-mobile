import 'package:material_ui/material_ui.dart';

/// Gradient button imitating the original lvButtons_H control.
class LvButton extends StatefulWidget {
  const LvButton({
    super.key,
    required this.caption,
    this.icon,
    this.tooltip,
    required this.onPressed,
    this.height = 44,
    this.fontSize = 14,
  });

  /// `&` mnemonic markers are removed (`&O K` -> `O K`).
  final String caption;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;

  @override
  State<LvButton> createState() => _LvButtonState();
}

class _LvButtonState extends State<LvButton> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final dark = Color.lerp(primary, const Color(0xFF000000), 0.15)!;
    final enabled = widget.onPressed != null;
    final colors = _pressed ? <Color>[dark, primary] : <Color>[primary, dark];
    Widget button = Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: Container(
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.icon != null) ...<Widget>[
                Icon(
                  widget.icon,
                  color: Colors.white,
                  size: widget.fontSize + 4,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  widget.caption.replaceAll('&', ''),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: widget.fontSize,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}
