import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

enum SiataStatusTone { success, warning, danger, info, neutral }

/// Accessible icon + text status pill (never colour-only).
class SiataStatusChip extends StatelessWidget {
  const SiataStatusChip({
    super.key,
    required this.label,
    this.tone = SiataStatusTone.neutral,
    this.icon,
  });

  final String label;
  final SiataStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final (bg, fg, defaultIcon) = _resolve(tokens, tone);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SiataSpacing.s2,
        vertical: SiataSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SiataRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon ?? defaultIcon, size: 14, color: fg),
          const SizedBox(width: SiataSpacing.s1),
          Text(
            label,
            style: SiataTypography.xs.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static (Color bg, Color fg, IconData icon) _resolve(
    SiataTokens tokens,
    SiataStatusTone tone,
  ) {
    switch (tone) {
      case SiataStatusTone.success:
        return (
          tokens.successSoft,
          tokens.success,
          Icons.check_circle_outline_rounded,
        );
      case SiataStatusTone.warning:
        return (
          tokens.warningSoft,
          tokens.warning,
          Icons.warning_amber_rounded,
        );
      case SiataStatusTone.danger:
        return (tokens.dangerSoft, tokens.danger, Icons.error_outline_rounded);
      case SiataStatusTone.info:
        return (tokens.infoSoft, tokens.info, Icons.info_outline_rounded);
      case SiataStatusTone.neutral:
        return (tokens.cardSubtle, tokens.textMuted, Icons.label_outline);
    }
  }
}
