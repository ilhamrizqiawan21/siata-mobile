import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';
import 'siata_button.dart';
import 'siata_status_chip.dart';

Future<void> showSiataToast(
  BuildContext context,
  String message, {
  SiataStatusTone tone = SiataStatusTone.info,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final tokens = SiataTokens.of(context);
  final IconData icon;
  final Color accent;
  switch (tone) {
    case SiataStatusTone.success:
      icon = Icons.check_circle_rounded;
      accent = tokens.success;
    case SiataStatusTone.warning:
      icon = Icons.warning_amber_rounded;
      accent = tokens.warning;
    case SiataStatusTone.danger:
      icon = Icons.error_rounded;
      accent = tokens.danger;
    case SiataStatusTone.info:
    case SiataStatusTone.neutral:
      icon = Icons.info_rounded;
      accent = tokens.info;
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SiataRadius.control),
          side: BorderSide(color: tokens.border),
        ),
        content: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: SiataSpacing.s2),
            Expanded(
              child: Text(
                message,
                style: SiataTypography.sm.copyWith(color: tokens.text),
              ),
            ),
          ],
        ),
      ),
    );
}

Future<bool> showSiataConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext ctx) {
      final tokens = SiataTokens.of(ctx);
      return AlertDialog(
        title: Text(
          title,
          style: SiataTypography.lg.copyWith(color: tokens.text),
        ),
        content: Text(
          message,
          style: SiataTypography.sm.copyWith(color: tokens.textMuted),
        ),
        actions: <Widget>[
          SiataButton(
            label: cancelLabel,
            variant: SiataButtonVariant.secondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          SiataButton(
            label: confirmLabel,
            variant: destructive
                ? SiataButtonVariant.destructive
                : SiataButtonVariant.primary,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      );
    },
  );
  return res ?? false;
}
