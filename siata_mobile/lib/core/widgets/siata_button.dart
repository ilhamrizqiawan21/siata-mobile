import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

enum SiataButtonVariant { primary, secondary, destructive, ghost }

/// Solid high-contrast Garuda button with 6dp radius, 48dp touch target,
/// 150ms motion, and an explicit 2px focus ring.
class SiataButton extends StatelessWidget {
  const SiataButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SiataButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.fullWidth = false,
    this.minHeight = SiataSizes.touchTarget,
  });

  final String label;
  final VoidCallback? onPressed;
  final SiataButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool fullWidth;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final duration = SiataMotion.duration(context);
    final effectivePressed = loading ? null : onPressed;

    Color bgColor(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return variant == SiataButtonVariant.ghost
            ? Colors.transparent
            : tokens.disabledBg;
      }
      final pressed = states.contains(WidgetState.pressed);
      final hovered = states.contains(WidgetState.hovered);
      switch (variant) {
        case SiataButtonVariant.primary:
          if (pressed) return tokens.primaryActive;
          if (hovered) return tokens.primaryHover;
          return tokens.primary;
        case SiataButtonVariant.secondary:
          if (pressed) return tokens.surfacePressed;
          if (hovered) return tokens.surfaceHover;
          return tokens.card;
        case SiataButtonVariant.destructive:
          if (pressed) return Color.lerp(tokens.danger, Colors.black, 0.16)!;
          if (hovered) return Color.lerp(tokens.danger, Colors.black, 0.08)!;
          return tokens.danger;
        case SiataButtonVariant.ghost:
          if (pressed) return tokens.surfacePressed;
          if (hovered) return tokens.surfaceHover;
          return Colors.transparent;
      }
    }

    Color fgColor(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return tokens.disabledText;
      }
      switch (variant) {
        case SiataButtonVariant.primary:
        case SiataButtonVariant.destructive:
          return Colors.white;
        case SiataButtonVariant.secondary:
          return tokens.text;
        case SiataButtonVariant.ghost:
          return tokens.primary;
      }
    }

    BorderSide sideFor(Set<WidgetState> states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: tokens.borderFocus, width: 2);
      }
      if (variant == SiataButtonVariant.secondary) {
        return BorderSide(color: tokens.border, width: 1);
      }
      return BorderSide.none;
    }

    final child = loading
        ? SizedBox(
            width: SiataSizes.iconInButton,
            height: SiataSizes.iconInButton,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == SiataButtonVariant.primary ||
                        variant == SiataButtonVariant.destructive
                    ? Colors.white
                    : tokens.primary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: SiataSizes.iconInButton),
                const SizedBox(width: SiataSpacing.s2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final style = ButtonStyle(
      animationDuration: duration,
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(fullWidth ? double.infinity : 64, minHeight),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(
          horizontal: SiataSpacing.s4,
          vertical: SiataSpacing.s2,
        ),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SiataRadius.control),
        ),
      ),
      side: WidgetStateProperty.resolveWith<BorderSide>(sideFor),
      backgroundColor: WidgetStateProperty.resolveWith<Color>(bgColor),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(fgColor),
      textStyle: WidgetStatePropertyAll<TextStyle>(
        SiataTypography.sm.copyWith(fontWeight: FontWeight.w600),
      ),
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: TextButton(
        onPressed: effectivePressed,
        style: style,
        child: child,
      ),
    );
  }
}
