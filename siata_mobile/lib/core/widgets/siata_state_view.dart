import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';
import 'siata_button.dart';
import 'siata_cards.dart';

enum SiataEmptyKind { empty, emptySearch, error, loading, localStorage }

/// Consistent state placeholder covering loading, empty, search-empty,
/// error, and local-storage guidance states.
class SiataStateView extends StatelessWidget {
  const SiataStateView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final SiataEmptyKind kind;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    if (kind == SiataEmptyKind.loading) {
      return SiataSectionCard(
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: tokens.primary,
              ),
            ),
            const SizedBox(width: SiataSpacing.s3),
            Expanded(
              child: Text(
                title,
                style: SiataTypography.sm.copyWith(color: tokens.textMuted),
              ),
            ),
          ],
        ),
      );
    }

    final (IconData icon, Color bg, Color fg) = switch (kind) {
      SiataEmptyKind.empty => (
        Icons.inbox_outlined,
        tokens.cardSubtle,
        tokens.textMuted,
      ),
      SiataEmptyKind.emptySearch => (
        Icons.search_off_rounded,
        tokens.infoSoft,
        tokens.info,
      ),
      SiataEmptyKind.error => (
        Icons.error_outline_rounded,
        tokens.dangerSoft,
        tokens.danger,
      ),
      SiataEmptyKind.localStorage => (
        Icons.storage_outlined,
        tokens.warningSoft,
        tokens.warning,
      ),
      SiataEmptyKind.loading => (
        Icons.hourglass_empty_rounded,
        tokens.cardSubtle,
        tokens.textMuted,
      ),
    };

    return SiataSectionCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(SiataRadius.control),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: fg),
          ),
          const SizedBox(height: SiataSpacing.s3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SiataTypography.sm.copyWith(
              color: tokens.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (message != null && message!.isNotEmpty) ...<Widget>[
            const SizedBox(height: SiataSpacing.s1),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: SiataTypography.xs.copyWith(color: tokens.textMuted),
            ),
          ],
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: SiataSpacing.s3),
            SiataButton(
              label: actionLabel!,
              variant: SiataButtonVariant.secondary,
              minHeight: SiataSizes.compactButtonHeight,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
