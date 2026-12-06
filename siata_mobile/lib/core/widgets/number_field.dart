import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'enter_next_form.dart';

/// Selects the whole text each time [node] gains focus, surviving tap-up
/// caret placement via two post-frame callbacks.
void attachSelectAll(FocusNode node, TextEditingController controller) {
  void selectAll() {
    if (node.hasFocus) {
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    }
  }

  node.addListener(() {
    if (!node.hasFocus) return;
    selectAll();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectAll();
      WidgetsBinding.instance.addPostFrameCallback((_) => selectAll());
    });
  });
}

/// Text colour that stays readable on the field's own fill. A field with an
/// explicit fill (legacy white inputs) gets a contrasting colour; otherwise it
/// follows the active theme so dark mode is not black-on-dark.
Color fieldTextColor(BuildContext context, InputDecoration? decoration) {
  final fill = (decoration?.filled ?? false) ? decoration?.fillColor : null;
  if (fill != null) {
    return fill.computeLuminance() > 0.5
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }
  return Theme.of(context).colorScheme.onSurface;
}

/// TextField accepting digits only.
class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    this.controller,
    this.focusNode,
    this.decoration,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final InputDecoration? decoration;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    attachSelectAll(_focus, _controller);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget field = TextField(
      controller: _controller,
      focusNode: _focus,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      scrollPadding: const EdgeInsets.only(bottom: 120),
      style: TextStyle(color: fieldTextColor(context, widget.decoration)),
      cursorColor: fieldTextColor(context, widget.decoration),
      textInputAction: widget.textInputAction,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
      decoration: widget.decoration,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
    if (widget.onSubmitted != null) {
      field = EnterSubmitShortcut(
        onEnter: () => widget.onSubmitted!(_controller.text),
        child: field,
      );
    }
    return field;
  }
}
