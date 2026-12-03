import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Wraps a form so Enter moves focus to the next field; Enter on the last
/// field calls [onSubmit]. Fields should use `TextInputAction.next` (soft
/// keyboard) and `TextInputAction.done` for the last one.
class EnterNextForm extends StatelessWidget {
  const EnterNextForm({super.key, required this.child, this.onSubmit});

  final Widget child;
  final VoidCallback? onSubmit;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.enter &&
        event.logicalKey != LogicalKeyboardKey.numpadEnter) {
      return KeyEventResult.ignored;
    }
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (primary == null || ctx == null) return KeyEventResult.ignored;
    final policy = FocusTraversalGroup.of(ctx);
    final last = policy.findLastFocus(primary, ignoreCurrentFocus: true);
    if (identical(last, primary)) {
      onSubmit?.call();
    } else {
      primary.nextFocus();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: child,
      ),
    );
  }
}
