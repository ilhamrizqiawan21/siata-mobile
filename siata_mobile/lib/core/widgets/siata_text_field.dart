import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

/// Standard Garuda input field with top label, crisp 1px/2px border states,
/// optional password visibility toggle, and inline validation message.
class SiataTextField extends StatefulWidget {
  const SiataTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool obscureText;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  @override
  State<SiataTextField> createState() => _SiataTextFieldState();
}

class _SiataTextFieldState extends State<SiataTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    Widget? suffixIcon = widget.suffix;
    if (widget.obscureText && suffixIcon == null) {
      suffixIcon = IconButton(
        tooltip: _obscured ? 'Tampilkan password' : 'Sembunyikan password',
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: SiataSizes.iconInButton,
          color: tokens.textMuted,
        ),
        onPressed: widget.enabled
            ? () => setState(() => _obscured = !_obscured)
            : null,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          widget.label,
          style: SiataTypography.xs.copyWith(
            color: hasError ? tokens.danger : tokens.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: SiataSpacing.s1 + 2),
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: widget.obscureText ? _obscured : false,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          style: SiataTypography.sm.copyWith(
            color: widget.enabled ? tokens.text : tokens.disabledText,
          ),
          cursorColor: tokens.primary,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: SiataTypography.sm.copyWith(color: tokens.textSubtle),
            filled: true,
            fillColor: widget.enabled ? tokens.card : tokens.disabledBg,
            prefixIcon: widget.prefixIcon,
            suffixIcon: suffixIcon,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: SiataSpacing.s3,
              vertical: SiataSpacing.s3,
            ),
            errorText: hasError ? widget.errorText : null,
            errorStyle: SiataTypography.xs.copyWith(color: tokens.danger),
            helperText: !hasError ? widget.helperText : null,
            helperStyle: SiataTypography.xs.copyWith(color: tokens.textMuted),
          ),
        ),
      ],
    );
  }
}
