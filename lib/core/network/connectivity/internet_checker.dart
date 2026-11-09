import 'dart:async';

import 'package:dio/dio.dart';

abstract interface class InternetChecker {
  Future<bool> hasInternet();
}

/// Asks a few well-known servers at once over HTTPS: online when any one
/// answers. Wi-Fi with no internet, or a hotel/café login page, fails
/// every request (HTTPS cannot be faked by a login page), so it counts as
/// offline.
class HttpInternetChecker implements InternetChecker {
  HttpInternetChecker({
    this._probeUrls = defaultProbeUrls,
    Duration timeout = const Duration(seconds: 5),
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: timeout,
               receiveTimeout: timeout,
               responseType: ResponseType.plain,
               // Any answer below 400 proves the server was reached.
               validateStatus: (status) => status != null && status < 400,
             ),
           );

  /// Different companies, so one being down or blocked is not "offline".
  static const List<String> defaultProbeUrls = [
    'https://clients3.google.com/generate_204',
    'https://www.cloudflare.com/cdn-cgi/trace',
    'https://captive.apple.com/hotspot-detect.html',
  ];

  final List<String> _probeUrls;
  final Dio _dio;

  @override
  Future<bool> hasInternet() {
    final Completer<bool> result = Completer<bool>();
    int failures = 0;
    for (final String url in _probeUrls) {
      _dio
          .get<String>(url)
          .then(
            (_) {
              if (!result.isCompleted) result.complete(true);
            },
            onError: (_) {
              if (++failures == _probeUrls.length && !result.isCompleted) {
                result.complete(false);
              }
            },
          );
    }
    if (_probeUrls.isEmpty) result.complete(false);
    return result.future;
  }
}
