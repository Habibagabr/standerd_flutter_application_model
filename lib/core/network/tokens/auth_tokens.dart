import 'package:flutter/foundation.dart';

/// The tokens a login, signup or refresh returns.
/// With the single strategy [refreshToken] is null.
@immutable
class AuthTokens {
  const AuthTokens({required this.accessToken, this.refreshToken});

  /// Reads the usual response shapes: `access_token` / `accessToken` /
  /// `token`, and `refresh_token` / `refreshToken`, at the top level or
  /// inside `data`.
  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> body = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final Object? access =
        body['access_token'] ?? body['accessToken'] ?? body['token'];
    if (access is! String || access.isEmpty) {
      throw const FormatException('The response has no access token');
    }
    final Object? refresh = body['refresh_token'] ?? body['refreshToken'];
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh is String && refresh.isNotEmpty ? refresh : null,
    );
  }

  final String accessToken;
  final String? refreshToken;

  @override
  bool operator ==(Object other) =>
      other is AuthTokens &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  // Tokens are secrets: never print them in logs.
  @override
  String toString() =>
      'AuthTokens(access: ***, refresh: ${refreshToken == null ? 'none' : '***'})';
}
