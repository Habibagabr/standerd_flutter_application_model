import 'package:flutter/foundation.dart';

import '../../../../core/utils/masking.dart';

/// Whether a contact is an email or a phone number.
enum ContactKind { email, phone }

/// How a user is reached: an email or a phone number. Used to log in, sign
/// up, and send codes.
@immutable
sealed class AuthContact {
  const AuthContact();

  /// An email when [input] has an @, else a phone number (in [dialCode]
  /// when it does not start with +).
  factory AuthContact.parse(String input, {String dialCode = '+20'}) {
    final String text = input.trim();
    if (text.contains('@')) return EmailContact(text.toLowerCase());
    return PhoneContact.parse(text, defaultDialCode: dialCode);
  }

  factory AuthContact.fromJson(Map<String, dynamic> json) =>
      switch (json['type']) {
        'phone' => PhoneContact(
          dialCode: json['dialCode'] as String,
          number: json['number'] as String,
        ),
        _ => EmailContact(json['value'] as String),
      };

  ContactKind get kind;

  /// What the API receives: the email, or the phone as +201012345689.
  String get value;

  /// For the screen: h••••a@hts.com, +20 ••••••••89.
  String get masked;

  Map<String, dynamic> toJson();
}

final class EmailContact extends AuthContact {
  const EmailContact(this.email);

  final String email;

  @override
  @override
  ContactKind get kind => ContactKind.email;

  @override
  String get value => email;

  @override
  String get masked => Masking.email(email);

  @override
  Map<String, dynamic> toJson() => {'type': 'email', 'value': email};

  @override
  bool operator ==(Object other) =>
      other is EmailContact && other.email == email;

  @override
  int get hashCode => email.hashCode;

  @override
  String toString() => 'EmailContact($masked)';
}

final class PhoneContact extends AuthContact {
  const PhoneContact({required this.dialCode, required this.number});

  /// "+20 010 1234 5689", "01012345689" (with [defaultDialCode]) or
  /// "+201012345689". Known dial codes are split off; the leading 0 of a
  /// national number is dropped.
  factory PhoneContact.parse(String input, {String defaultDialCode = '+20'}) {
    String digits = input.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('00')) digits = '+${digits.substring(2)}';
    if (digits.startsWith('+')) {
      for (final String code in dialCodes) {
        if (digits.startsWith(code)) {
          return PhoneContact(
            dialCode: code,
            number: digits.substring(code.length),
          );
        }
      }
      return PhoneContact(dialCode: '', number: digits);
    }
    return PhoneContact(
      dialCode: defaultDialCode,
      number: digits.replaceFirst(RegExp('^0+'), ''),
    );
  }

  /// The dial codes the phone field offers, longest first for parsing.
  static const List<String> dialCodes = [
    '+966', '+971', '+965', '+974', '+973', '+968', '+962', //
    '+20', '+44', '+1',
  ];

  final String dialCode;

  /// The national number without its leading 0.
  final String number;

  @override
  @override
  ContactKind get kind => ContactKind.phone;

  @override
  String get value => '$dialCode$number';

  @override
  String get masked => Masking.phone(number, dialCode: dialCode);

  @override
  Map<String, dynamic> toJson() => {
    'type': 'phone',
    'dialCode': dialCode,
    'number': number,
  };

  @override
  bool operator ==(Object other) =>
      other is PhoneContact && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PhoneContact($masked)';
}
