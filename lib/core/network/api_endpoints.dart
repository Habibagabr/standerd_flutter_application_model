/// API paths, relative to `EnvConfig.baseUrl`. Change them to match your
/// backend.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String signup = '/auth/register';
  static const String logout = '/auth/logout';

  /// Takes the refresh token and returns a new access token. Only used with
  /// the accessRefresh token strategy.
  static const String refreshToken = '/auth/refresh';

  /// Takes one file as multipart/form-data (field "file"). app_upload.
  static const String upload = '/files';

  /// Takes `{"locations": [Position.toJson(), ...]}`. app_location.
  static const String locations = '/tracking/locations';
}
