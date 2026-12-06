import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Intercepts physical Enter / NumpadEnter so selected text is not cleared
/// before [onEnter] runs.
class EnterSubmitShortcut extends StatelessWidget {
  const EnterSubmitShortcut({
    super.key,
    required this.onEnter,
    required this.child,
  });

  final VoidCallback onEnter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.enter): onEnter,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): onEnter,
      },
      child: child,
    );
  }
}

/// Wraps a form so Enter moves focus to the next field; Enter on the last
/// field calls [onSubmit].
class EnterNextForm extends StatelessWidget {
  const EnterNextForm({super.key, required this.child, this.onSubmit});

  final Widget child;
  final VoidCallback? onSubmit;

  void _handleEnter() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (primary == null || ctx == null) return;
    final policy = FocusTraversalGroup.of(ctx);
    final last = policy.findLastFocus(primary, ignoreCurrentFocus: true);
    if (identical(last, primary)) {
      onSubmit?.call();
    } else {
      primary.nextFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: EnterSubmitShortcut(onEnter: _handleEnter, child: child),
    );
  }
}
