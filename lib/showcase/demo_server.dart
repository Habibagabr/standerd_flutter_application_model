import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/error/reporting/error_reporter.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';

/// A server inside the showcase, so the network demos work without a
/// backend. Paths:
///
/// - `/products`: 200 with a list
/// - `/missing`: 404, `/server`: 500, `/offline`: no connection
/// - `/broken`: 200 with JSON the app does not expect
/// - `/slow`: answers after 8 s (or never, if cancelled first)
/// - `/search`: answers after 1.5 s
class DemoServer implements HttpClientAdapter {
  DemoServer._();

  static final DemoServer instance = DemoServer._();

  /// What the server saw, newest first, for the demos to show.
  final ValueNotifier<List<String>> log = ValueNotifier(const []);

  void _record(String line) {
    final String time = DateTime.now().toIso8601String().substring(11, 19);
    log.value = ['$time  $line', ...log.value.take(19)];
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.path;
    _record('GET $path');
    cancelFuture?.then((_) => _record('CANCELLED $path'));

    switch (path) {
      case '/slow':
        await Future<void>.delayed(const Duration(seconds: 8));
        return _json(200, {'done': true});
      case '/search':
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        return _json(200, {
          'data': [
            {'id': 1, 'name': 'Result for "${options.queryParameters['q']}"'},
          ],
        });
    }

    await Future<void>.delayed(const Duration(milliseconds: 400));
    switch (path) {
      case '/products':
        return _json(200, {
          'data': [
            {'id': 1, 'name': 'Running shoes'},
            {'id': 2, 'name': 'Backpack'},
            {'id': 3, 'name': 'Water bottle'},
          ],
        });
      case '/broken':
        return _json(200, {'data': 'not a list'});
      case '/server':
        return _json(500, {'message': 'Internal error'});
      case '/offline':
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'Showcase: no route to host',
        );
      default:
        return _json(404, {'message': 'Not found'});
    }
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// An [ApiClient] that talks to [DemoServer], built the same way as the
/// app's (errors reported to the app's reporter).
final ApiClient demoApi = ApiClient(
  Dio(BaseOptions(baseUrl: 'https://showcase.local'))
    ..httpClientAdapter = DemoServer.instance,
  reporter: getIt<AppErrorReporter>(),
);

/// Reads `{"data": [{"name": …}]}` into names.
List<String> productNames(Object? json) => [
  for (final item in (json! as Map)['data'] as List)
    (item as Map)['name'] as String,
];
