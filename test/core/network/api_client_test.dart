import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/cubits/cancel_on_close.dart';
import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_action_cubit.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_action_state.dart';

import '../error/global_error_handler_test.dart' show RecordingReporter;

/// A server in memory. `/slow` waits until the request is cancelled.
class FakeApi implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  int cancelled = 0;
  final Completer<void> slowStarted = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    switch (options.path) {
      case '/tickets':
        return _json(200, {
          'data': [
            {'id': 1},
            {'id': 2},
          ],
        });
      case '/missing':
        return _json(404, {'message': 'not found'});
      case '/offline':
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'no route',
        );
      case '/slow':
        if (!slowStarted.isCompleted) slowStarted.complete();
        await cancelFuture;
        cancelled++;
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
        );
      default:
        return _json(204, null);
    }
  }

  ResponseBody _json(int status, Object? body) => ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

List<int> ids(Object? json) => [
  for (final item in (json! as Map)['data'] as List) (item as Map)['id'] as int,
];

/// A screen cubit like the app's: loads with its own token.
class TicketsCubit extends Cubit<String> with BasicCubit {
  TicketsCubit(this.api) : super('idle');

  final ApiClient api;

  Future<void> load(String path) async {
    emit('loading');
    handle(
      await api.get(path, cancelToken: cancelToken, parse: ids),
      onSuccess: (data) => emit('loaded $data'),
      onFailure: (failure) => emit('error ${failure.type.name}'),
    );
  }

  Future<void> search(String text) async {
    handle(
      await api.get('/slow', cancelToken: cancelTokenFor('search'), parse: ids),
      onSuccess: (_) => emit('found'),
      onFailure: (_) => emit('search error'),
    );
  }
}

void main() {
  late FakeApi server;
  late RecordingReporter reporter;
  late ApiClient api;

  setUp(() {
    server = FakeApi();
    reporter = RecordingReporter();
    api = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
      reporter: reporter,
    );
  });

  group('ApiClient: safe calls', () {
    test('success: the parsed data, with the token on the request', () async {
      final CancelToken token = CancelToken();
      final result = await api.get('/tickets', cancelToken: token, parse: ids);
      expect(result, isA<ApiSuccess<List<int>>>());
      expect(result.dataOrNull, [1, 2]);
      expect(server.requests.single.cancelToken, same(token));
    });

    test('HTTP errors come back as a failure, never thrown', () async {
      final result = await api.get(
        '/missing',
        cancelToken: CancelScope.app,
        parse: ids,
      );
      expect(
        result,
        isA<ApiFailure<List<int>>>().having(
          (f) => f.failure.type,
          'type',
          ApiErrorType.notFound,
        ),
      );
    });

    test('no connection: a noInternet failure', () async {
      final result = await api.post(
        '/offline',
        cancelToken: CancelScope.app,
        parse: ApiClient.ignoreBody,
      );
      expect((result as ApiFailure).failure.type, ApiErrorType.noInternet);
    });

    test(
      'a parser that throws is a reported bug, not a server error',
      () async {
        final result = await api.get(
          '/tickets',
          cancelToken: CancelScope.app,
          parse: (json) => (json! as Map)['missing'] as String,
        );
        expect((result as ApiFailure).failure.type, ApiErrorType.unknown);
        expect(reporter.errors.single.reason, 'parse GET /tickets');
      },
    );

    test('a body you do not need: ignoreBody', () async {
      final result = await api.delete(
        '/tickets/1',
        cancelToken: CancelScope.app,
        parse: ApiClient.ignoreBody,
      );
      expect(result, isA<ApiSuccess<void>>());
    });

    test('a cancel is a failure marked isCancelled', () async {
      final CancelToken token = CancelToken();
      final Future<ApiResult<List<int>>> pending = api.get(
        '/slow',
        cancelToken: token,
        parse: ids,
      );
      await server.slowStarted.future;
      token.cancel();
      expect((await pending as ApiFailure).isCancelled, isTrue);
    });
  });

  group('ApiResult', () {
    test('guard turns throws into failures', () async {
      final result = await ApiResult.guard<int>(() => throw StateError('x'));
      expect((result as ApiFailure).failure.type, ApiErrorType.unknown);
      expect((await ApiResult.guard(() async => 3)).dataOrNull, 3);
    });

    test('map and then chain only after a success', () async {
      const ApiResult<int> ok = ApiSuccess(2);
      expect(ok.map((v) => v * 10).dataOrNull, 20);
      expect((await ok.then((v) async => ApiSuccess('$v!'))).dataOrNull, '2!');

      final ApiResult<int> failed = await ApiResult.guard<int>(
        () => throw StateError('x'),
      );
      var called = false;
      await failed.then((v) async {
        called = true;
        return ApiSuccess(v);
      });
      expect(called, isFalse);
    });
  });

  group('CancelOnClose', () {
    test('closing the cubit cancels its request; nothing is shown', () async {
      final TicketsCubit cubit = TicketsCubit(api);
      final List<String> states = [];
      final sub = cubit.stream.listen(states.add);

      final Future<void> loading = cubit.load('/slow');
      await server.slowStarted.future;
      await cubit.close(); // the screen is popped
      await loading;
      await sub.cancel();

      expect(server.cancelled, 1, reason: 'the request was really cancelled');
      expect(states, ['loading'], reason: 'no error, no crash after close');
    });

    test('a finished request still reaches the screen', () async {
      final TicketsCubit cubit = TicketsCubit(api);
      await cubit.load('/tickets');
      expect(cubit.state, 'loaded [1, 2]');
      await cubit.load('/missing');
      expect(cubit.state, 'error notFound');
      await cubit.close();
    });

    test('cancelTokenFor: a new search cancels the previous one', () async {
      final TicketsCubit cubit = TicketsCubit(api);
      unawaited(cubit.search('a'));
      await server.slowStarted.future;
      unawaited(cubit.search('ab'));
      await pumpEventQueue();
      expect(server.cancelled, 1, reason: '"a" was cancelled by "ab"');

      await cubit.close();
      await pumpEventQueue();
      expect(server.cancelled, 2, reason: '"ab" is cancelled on close');
    });
  });

  test(
    'AuthActionCubit: leaving the screen cancels and shows nothing',
    () async {
      final AuthActionCubit<List<int>> cubit = AuthActionCubit<List<int>>();
      final List<AuthActionState<List<int>>> states = [];
      final sub = cubit.stream.listen(states.add);

      final Future<void> running = cubit.run(
        (cancelToken) => api.get('/slow', cancelToken: cancelToken, parse: ids),
      );
      await server.slowStarted.future;
      await cubit.close();
      await running;
      await sub.cancel();

      expect(server.cancelled, 1);
      expect(states, [const AuthActionState<List<int>>.loading()]);
    },
  );
}
