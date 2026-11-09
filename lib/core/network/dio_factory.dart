import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env_config.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'ssl/ssl_pinning.dart';
import 'tokens/token_manager.dart';

/// Builds the app's Dio clients from the [EnvConfig] of the build.
abstract final class DioFactory {
  static const Duration _timeout = Duration(seconds: 30);

  /// The client every repository uses: base URL from the config, JSON,
  /// the app language in `Accept-Language` (so the server can answer in
  /// it), the [AuthInterceptor] for tokens, and [onConnectionError] when a
  /// request cannot reach the server (re-checks the internet).
  static Dio create({
    required EnvConfig env,
    required TokenManager tokenManager,
    required VoidCallback onSessionExpired,
    required String Function() languageCode,
    VoidCallback? onConnectionError,
  }) {
    final Dio dio = createBare(env, languageCode: languageCode);
    dio.interceptors.add(
      AuthInterceptor(
        tokenManager: tokenManager,
        dio: dio,
        onSessionExpired: onSessionExpired,
      ),
    );
    if (onConnectionError != null) {
      dio.interceptors.add(
        ConnectivityInterceptor(onConnectionError: onConnectionError),
      );
    }
    if (kDebugMode) {
      // Method, URL and status only: bodies and headers carry tokens.
      dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          responseHeader: false,
          responseBody: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }
    return dio;
  }

  /// A client without the token interceptor: for the refresh request.
  static Dio createBare(EnvConfig env, {String Function()? languageCode}) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: env.baseUrl,
        connectTimeout: _timeout,
        sendTimeout: _timeout,
        receiveTimeout: _timeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      ),
    );
    // SSL pinning for the API, when the env turns it on and the API is
    // https. An http:// API (e.g. a local server) is never pinned.
    if (env.usesSslPinning) {
      dio.httpClientAdapter = SslPinning(env.ssl.pins)
          .adapterFor(Uri.parse(env.baseUrl).host);
    } else if (kDebugMode && env.ssl.pinningEnabled) {
      debugPrint('SSL pinning is off: ${env.baseUrl} is not https.');
    }
    if (languageCode != null) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['Accept-Language'] = languageCode();
            handler.next(options);
          },
        ),
      );
    }
    return dio;
  }
}
