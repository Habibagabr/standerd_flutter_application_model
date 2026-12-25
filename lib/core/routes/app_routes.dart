abstract final class AppRoutes {
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  /// Arguments: the `OtpSession` of the code that was sent.
  static const String otp = '/otp';

  /// Arguments: the reset token (String) of a verified code.
  static const String newPassword = '/new-password';

  /// Arguments: `RecordViolationArgs` (category, and the draft id to resume).
  static const String recordViolation = '/record-violation';
}
