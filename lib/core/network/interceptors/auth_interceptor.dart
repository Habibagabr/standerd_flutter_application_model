import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../tokens/token_manager.dart';

/// Adds `Authorization: Bearer <token>` to every request, and handles a
/// 401 the way the token strategy says:
///
/// * a new access token (accessRefresh): the request is sent again with it
///   and the caller gets that answer, never seeing the 401;
/// * no new token (single, or the refresh failed): the tokens are cleared,
///   [onSessionExpired] runs (the app goes to login) and the 401 goes on to
///   the caller.
///
/// Requests that must go without a token (login, signup) set
/// `options: Options(extra: {AuthInterceptor.skipAuth: true})`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._tokenManager,
    required this._dio,
    required this._onSessionExpired,
  });

  final TokenManager _tokenManager;

  /// The same client, to send the request again after a refresh.
  final Dio _dio;
  final VoidCallback _onSessionExpired;

  /// `extra` key: send this request without the token.
  static const String skipAuth = 'skipAuth';

  /// `extra` key set on the second try, so a request is retried only once.
  static const String _retried = 'authRetried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] != true) {
      final String? token = await _tokenManager.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra[skipAuth] == true ||
        request.extra[_retried] == true) {
      return handler.next(err);
    }

    final String? newToken = await _tokenToRetryWith(request);
    if (newToken == null) {
      await _tokenManager.clear();
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      request.headers['Authorization'] = 'Bearer $newToken';
      request.extra[_retried] = true;
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// A request sent with an old token may fail after another request has
  /// already refreshed it: then retry with the stored token, no refresh.
  Future<String?> _tokenToRetryWith(RequestOptions request) async {
    final String? sent = (request.headers['Authorization'] as String?)
        ?.replaceFirst('Bearer ', '');
    final String? stored = await _tokenManager.accessToken;
    if (stored != null && stored != sent) return stored;
    return _tokenManager.refreshAccessToken();
  }
}
