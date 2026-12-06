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
      // Fields are white-filled; the theme's body colour is FORECOLOR (white).
      style: const TextStyle(color: Colors.black),
      cursorColor: Colors.black,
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
