import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Calls [_onConnectionError] when a request cannot reach the server, so
/// the offline banner shows at once instead of at the next timed check.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({required this._onConnectionError});

  final VoidCallback _onConnectionError;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout) {
      _onConnectionError();
    }
    handler.next(err);
  }
}
