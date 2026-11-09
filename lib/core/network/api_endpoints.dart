/// API paths, relative to `EnvConfig.baseUrl`. Change them to match your
/// backend.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String signup = '/auth/register';
  static const String logout = '/auth/logout';

  /// Takes the refresh token and returns a new access token. Only used with
  /// the accessRefresh token strategy.
  static const String refreshToken = '/auth/refresh';

  /// One-time codes: sign-up confirmation and password reset.
  static const String forgotPassword = '/auth/forgot-password';
  static const String resendOtp = '/auth/otp/resend';
  static const String verifyOtp = '/auth/otp/verify';
  static const String resetPassword = '/auth/reset-password';

  /// POST: a token for biometric login on this phone; DELETE: revoke it.
  static const String biometricEnable = '/auth/biometric';

  /// Takes the biometric token, returns tokens and the user like login.
  static const String biometricLogin = '/auth/biometric/login';

  /// Takes one file as multipart/form-data (field "file"). app_upload.
  static const String upload = '/files';

  /// Takes `{"locations": [Position.toJson(), ...]}`. app_location.
  static const String locations = '/tracking/locations';
}
