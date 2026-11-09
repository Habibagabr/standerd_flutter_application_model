import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/localization_extension.dart';
import '../utils/debouncer.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onDebouncedChanged,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.onSubmitted,
    this.onTap,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints,
  });

  final TextEditingController? controller;

  /// Starting text when no [controller] is given.
  final String? initialValue;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;

  /// Widget at the end of the field. Ignored when [isPassword] is true,
  /// which puts the show/hide button there instead.
  final Widget? suffixIcon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Returns an error message to show under the field, or null when valid.
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;

  /// Called with the text once the user stops typing for [debounceDuration].
  /// Use it for search; pressing the keyboard's done/search runs it at once.
  final ValueChanged<String>? onDebouncedChanged;
  final Duration debounceDuration;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool enabled;
  final bool readOnly;

  /// Lines the field shows; more than 1 makes it a multi-line text area.
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.isPassword;
  late final Debouncer _debouncer = Debouncer(delay: widget.debounceDuration);

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    widget.onChanged?.call(text);
    if (widget.onDebouncedChanged != null) {
      _debouncer.run(() => widget.onDebouncedChanged!(text));
    }
  }

  void _onSubmitted(String text) {
    if (widget.onDebouncedChanged != null) {
      _debouncer.flush(() => widget.onDebouncedChanged!(text));
    }
    widget.onSubmitted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.controller == null ? widget.initialValue : null,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: _obscured,
      enableSuggestions: !widget.isPassword,
      autocorrect: !widget.isPassword,
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: _onChanged,
      onFieldSubmitted: _onSubmitted,
      onTap: widget.onTap,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        alignLabelWithHint: widget.maxLines > 1,
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                tooltip: _obscured
                    ? context.tr.showPassword
                    : context.tr.hidePassword,
                icon: Icon(
                  _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
