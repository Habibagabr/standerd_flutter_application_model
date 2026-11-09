/// Hides most of an email or phone number, so a screen can say where a
/// code went without showing the whole contact.
abstract final class Masking {
  static const String dot = '•';

  /// habiba@hts.com → h••••a@hts.com, ab@x.com → a••••@x.com.
  /// Always four dots, so the length of the name is not shown.
  static String email(String email) {
    final int at = email.indexOf('@');
    if (at <= 0) return email;
    final String name = email.substring(0, at);
    final String domain = email.substring(at);
    final String last = name.length > 2 ? name[name.length - 1] : '';
    return '${name[0]}${dot * 4}$last$domain';
  }

  /// +20 1012345689 → +20 ••••••••89: the country code and the last
  /// [visibleDigits] digits stay.
  static String phone(
    String nationalNumber, {
    String dialCode = '',
    int visibleDigits = 2,
  }) {
    final String digits = nationalNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= visibleDigits) return '$dialCode $digits'.trim();
    final int hidden = digits.length - visibleDigits;
    return '$dialCode ${dot * hidden}${digits.substring(hidden)}'.trim();
  }
}
