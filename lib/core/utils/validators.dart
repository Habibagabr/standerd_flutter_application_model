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

  /// Required, 7 to 15 digits (spaces and dashes allowed).
  static FormFieldValidator<String> phone(BuildContext context) => (value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) return context.tr.fieldRequired;
    return isPhone(text) ? null : context.tr.invalidPhone;
  };

  /// Required, and an email or a phone number.
  static FormFieldValidator<String> emailOrPhone(BuildContext context) =>
      (value) {
        final String text = (value ?? '').trim();
        if (text.isEmpty) return context.tr.fieldRequired;
        final bool valid = text.contains('@')
            ? _emailPattern.hasMatch(text)
            : isPhone(text);
        return valid ? null : context.tr.invalidEmailOrPhone;
      };

  /// Shaped like a phone number: 7–15 digits, an optional leading +.
  static bool isPhone(String text) {
    if (!RegExp(r'^\+?[\d\s\-()]+$').hasMatch(text)) return false;
    final int digits = text.replaceAll(RegExp(r'\D'), '').length;
    return digits >= 7 && digits <= 15;
  }

  /// The same text as [other] (e.g. "confirm password").
  static FormFieldValidator<String> matches(
    BuildContext context,
    String Function() other,
  ) => (value) {
    if ((value ?? '').isEmpty) return context.tr.fieldRequired;
    return value == other() ? null : context.tr.passwordsDontMatch;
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
