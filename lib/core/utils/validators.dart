import 'package:flutter/material.dart';

import '../extensions/localization_extension.dart';

/// Form validators with translated messages, for `AppTextField.validator`:
/// `validator: AppValidators.email(context)`.
abstract final class AppValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Not empty (spaces only counts as empty).
  static FormFieldValidator<String> required(BuildContext context) =>
      (value) => (value ?? '').trim().isEmpty ? context.tr.fieldRequired : null;

  /// Required and shaped like name@domain.com.
  static FormFieldValidator<String> email(BuildContext context) => (value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) return context.tr.fieldRequired;
    return _emailPattern.hasMatch(text) ? null : context.tr.invalidEmail;
  };

  /// Required and at least [minLength] characters.
  static FormFieldValidator<String> password(
    BuildContext context, {
    int minLength = 6,
  }) => (value) {
    final String text = value ?? '';
    if (text.isEmpty) return context.tr.fieldRequired;
    return text.length < minLength
        ? context.tr.passwordTooShort(minLength)
        : null;
  };
}
