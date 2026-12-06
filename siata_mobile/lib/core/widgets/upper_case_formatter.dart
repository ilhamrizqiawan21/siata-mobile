import 'package:flutter/services.dart';

/// Forces typed text to upper case, like the original
/// `KeyAscii = Asc(UCase(Chr(KeyAscii)))` KeyPress handlers.
class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

const List<TextInputFormatter> upperCaseInput = <TextInputFormatter>[
  UpperCaseTextFormatter(),
];
