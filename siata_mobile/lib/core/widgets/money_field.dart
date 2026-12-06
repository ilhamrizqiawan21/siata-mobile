import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../format/money.dart';
import 'enter_next_form.dart';
import 'number_field.dart';

/// Re-formats input as rupiah with live thousand separators (int only).
class _MoneyFormatter extends TextInputFormatter {
  _MoneyFormatter(this.allowNegative);

  final bool allowNegative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final negative = allowNegative && raw.contains('-');
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 15) digits = digits.substring(0, 15);
    String text;
    if (digits.isEmpty) {
      text = negative ? '-' : '';
    } else {
      text = '${negative ? '-' : ''}${fmtRp(int.parse(digits))}';
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Right-aligned money input with `Rp` prefix. Value is an `int` of rupiah.
class MoneyField extends StatefulWidget {
  const MoneyField({
    super.key,
    this.controller,
    this.focusNode,
    this.allowNegative = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.labelText,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool allowNegative;
  final ValueChanged<int>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final String? labelText;

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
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
      textAlign: TextAlign.right,
      // Fields are white-filled; the theme's body colour is FORECOLOR (white).
      style: const TextStyle(color: Colors.black),
      cursorColor: Colors.black,
      keyboardType: TextInputType.numberWithOptions(
        signed: widget.allowNegative,
      ),
      textInputAction: widget.textInputAction,
      inputFormatters: <TextInputFormatter>[
        _MoneyFormatter(widget.allowNegative),
      ],
      decoration: InputDecoration(
        prefixText: 'Rp ',
        prefixStyle: const TextStyle(color: Colors.black),
        labelText: widget.labelText,
        filled: true,
        fillColor: Colors.white,
      ),
      onChanged: (String v) => widget.onChanged?.call(parseRp(v)),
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
