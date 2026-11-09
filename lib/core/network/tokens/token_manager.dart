import 'dart:async';

import 'package:dio/dio.dart';

import '../../config/env_config.dart';
import '../api_endpoints.dart';
import 'auth_tokens.dart';
import 'token_storage.dart';

/// Holds the session's tokens and decides what a 401 means. The
/// `tokenStrategy` in `config/<env>.json` picks the implementation:
///
/// * [SingleTokenManager]: one token; a 401 ends the session.
/// * [AccessRefreshTokenManager]: a 401 gets a new access token with the
///   refresh token, and the request is sent again.
///
/// The AuthInterceptor uses it on every request; the AuthRepository saves
/// the tokens a login returns and clears them on logout.
sealed class TokenManager {
  TokenManager(this.storage);

  /// The manager for [strategy]. [refreshDio] sends the refresh request; it
  /// must not have the AuthInterceptor, or a failing refresh would loop.
  factory TokenManager.forStrategy(
    TokenStrategy strategy, {
    required TokenStorage storage,
    required Dio refreshDio,
  }) => switch (strategy) {
    TokenStrategy.single => SingleTokenManager(storage),
    TokenStrategy.accessRefresh => AccessRefreshTokenManager(
      storage,
      refreshDio,
    ),
  };

  final TokenStorage storage;

  Future<String?> get accessToken => storage.readAccessToken();

  Future<void> saveTokens(AuthTokens tokens) => storage.save(tokens);

  Future<void> clear() => storage.clear();

  /// Called after a 401. Returns a new access token to retry with, or null
  /// when the session cannot be saved and the user must log in again.
  Future<String?> refreshAccessToken();
}

/// One token from login, sent until the server rejects it.
final class SingleTokenManager extends TokenManager {
  SingleTokenManager(super.storage);

  /// Nothing to refresh with: the session is over.
  @override
  Future<String?> refreshAccessToken() async => null;
}

/// A short-lived access token, renewed with the refresh token on a 401.
final class AccessRefreshTokenManager extends TokenManager {
  AccessRefreshTokenManager(super.storage, this._refreshDio);

  final Dio _refreshDio;

  /// The refresh in flight. Requests that fail together wait for this one
  /// instead of each sending a refresh (the second would use a refresh
  /// token the first already spent).
  Completer<String?>? _refreshing;

  @override
  Future<String?> refreshAccessToken() {
    final Completer<String?>? running = _refreshing;
    if (running != null) return running.future;

    final Completer<String?> completer = Completer<String?>();
    _refreshing = completer;
    _refresh().then(completer.complete).whenComplete(() => _refreshing = null);
    return completer.future;
  }

  Future<String?> _refresh() async {
    final String? refreshToken = await storage.readRefreshToken();
    if (refreshToken == null) return null;
    try {
      final Response<dynamic> response = await _refreshDio.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      final AuthTokens tokens = AuthTokens.fromJson(
        response.data as Map<String, dynamic>,
      );
      await storage.save(tokens);
      return tokens.accessToken;
    } catch (_) {
      // Refresh token expired or revoked, or the server is unreachable.
      return null;
    }
  }
}
