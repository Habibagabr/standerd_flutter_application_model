import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';

/// A server in memory. `/data` needs `Bearer <validToken>`; `/auth/refresh`
/// trades `refresh-1` for a new pair and rejects anything else.
class FakeServer implements HttpClientAdapter {
  String validToken = 'access-1';
  bool refreshWorks = true;

  /// Rejects every token, even a freshly refreshed one.
  bool rejectAll = false;
  int refreshCalls = 0;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // A little delay so parallel requests really overlap.
    await Future<void>.delayed(const Duration(milliseconds: 10));

    if (options.path == ApiEndpoints.refreshToken) {
      refreshCalls++;
      final body = options.data as Map<String, dynamic>;
      if (!refreshWorks || body['refresh_token'] != 'refresh-1') {
        return _json(401, {'message': 'refresh token expired'});
      }
      validToken = 'access-2';
      return _json(200, {
        'access_token': 'access-2',
        'refresh_token': 'refresh-2',
      });
    }

    if (rejectAll || options.headers['Authorization'] != 'Bearer $validToken') {
      return _json(401, {'message': 'token expired'});
    }
    return _json(200, {'ok': true, 'path': options.path});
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

/// The app's client and token manager for [strategy], talking to [server].
class Harness {
  Harness(TokenStrategy strategy, {Map<String, String> stored = const {}}) {
    FlutterSecureStorage.setMockInitialValues(Map.of(stored));
    final env = EnvConfig(
      environment: AppEnvironment.dev,
      baseUrl: 'https://api.test',
      tokenStrategy: strategy,
    );
    storage = TokenStorage();
    final Dio refreshDio = DioFactory.createBare(env)
      ..httpClientAdapter = server;
    manager = TokenManager.forStrategy(
      strategy,
      storage: storage,
      refreshDio: refreshDio,
    );
    dio = DioFactory.create(
      env: env,
      tokenManager: manager,
      onSessionExpired: () => sessionExpired++,
      languageCode: () => 'ar',
    )..httpClientAdapter = server;
  }

  final FakeServer server = FakeServer();
  late final TokenStorage storage;
  late final TokenManager manager;
  late final Dio dio;
  int sessionExpired = 0;
}

const Map<String, String> loggedIn = {
  'access_token': 'access-1',
  'refresh_token': 'refresh-1',
};

/// Logged in with an access token the server no longer accepts.
const Map<String, String> expiredAccess = {
  'access_token': 'access-old',
  'refresh_token': 'refresh-1',
};

Matcher isStatus(int code) =>
    isA<DioException>().having((e) => e.response?.statusCode, 'status', code);

void main() {
  test('The config strategy picks the manager', () {
    expect(Harness(TokenStrategy.single).manager, isA<SingleTokenManager>());
    expect(
      Harness(TokenStrategy.accessRefresh).manager,
      isA<AccessRefreshTokenManager>(),
    );
  });

  for (final strategy in TokenStrategy.values) {
    group('Both strategies (${strategy.name})', () {
      test('send the token, the language and the base URL', () async {
        final h = Harness(strategy, stored: loggedIn);
        final response = await h.dio.get<dynamic>('/data');

        expect(response.statusCode, 200);
        final sent = h.server.requests.single;
        expect(sent.headers['Authorization'], 'Bearer access-1');
        expect(sent.headers['Accept-Language'], 'ar');
        expect(sent.uri.toString(), 'https://api.test/data');
      });

      test('skipAuth requests go without the token', () async {
        final h = Harness(strategy, stored: loggedIn);
        await expectLater(
          h.dio.get<dynamic>(
            '/data',
            options: Options(extra: {AuthInterceptor.skipAuth: true}),
          ),
          throwsA(isStatus(401)),
        );
        expect(h.server.requests.single.headers['Authorization'], isNull);
        // A login-style 401 is not a dead session.
        expect(h.sessionExpired, 0);
        expect(await h.storage.readAccessToken(), 'access-1');
      });

      test('logged out: no Authorization header', () async {
        final h = Harness(strategy);
        await expectLater(h.dio.get<dynamic>('/data'), throwsA(isStatus(401)));
        expect(h.server.requests.first.headers['Authorization'], isNull);
      });
    });
  }

  group('Single token', () {
    test('a 401 ends the session: no refresh, tokens cleared', () async {
      final h = Harness(TokenStrategy.single, stored: expiredAccess);

      await expectLater(h.dio.get<dynamic>('/data'), throwsA(isStatus(401)));

      expect(h.server.refreshCalls, 0);
      expect(h.sessionExpired, 1);
      expect(await h.storage.readAccessToken(), isNull);
      expect(await h.storage.readRefreshToken(), isNull);
    });
  });

  group('Access + refresh token', () {
    test('a 401 refreshes, retries, and the caller gets the answer', () async {
      final h = Harness(TokenStrategy.accessRefresh, stored: expiredAccess);

      final response = await h.dio.get<dynamic>('/data');

      expect(response.statusCode, 200);
      expect(h.server.refreshCalls, 1);
      expect(h.sessionExpired, 0);
      expect(await h.storage.readAccessToken(), 'access-2');
      expect(await h.storage.readRefreshToken(), 'refresh-2');
      expect(
        h.server.requests.last.headers['Authorization'],
        'Bearer access-2',
      );
    });

    test('requests failing together share one refresh', () async {
      final h = Harness(TokenStrategy.accessRefresh, stored: expiredAccess);

      final responses = await Future.wait([
        h.dio.get<dynamic>('/a'),
        h.dio.get<dynamic>('/b'),
        h.dio.get<dynamic>('/c'),
      ]);

      expect(responses.map((r) => r.statusCode), [200, 200, 200]);
      expect(h.server.refreshCalls, 1);
      expect(h.sessionExpired, 0);
    });

    test('a failed refresh ends the session and clears the tokens', () async {
      final h = Harness(TokenStrategy.accessRefresh, stored: expiredAccess)
        ..server.refreshWorks = false;

      await expectLater(h.dio.get<dynamic>('/data'), throwsA(isStatus(401)));

      expect(h.server.refreshCalls, 1);
      expect(h.sessionExpired, 1);
      expect(await h.storage.readAccessToken(), isNull);
      expect(await h.storage.readRefreshToken(), isNull);
    });

    test(
      'no refresh token saved: the session ends without a refresh call',
      () async {
        final h = Harness(
          TokenStrategy.accessRefresh,
          stored: {'access_token': 'access-old'},
        );

        await expectLater(h.dio.get<dynamic>('/data'), throwsA(isStatus(401)));
        expect(h.server.refreshCalls, 0);
        expect(h.sessionExpired, 1);
      },
    );

    test('a request is retried only once', () async {
      final h = Harness(TokenStrategy.accessRefresh, stored: expiredAccess);
      // The server refreshes but then still rejects the new token.
      h.server.rejectAll = true;

      await expectLater(h.dio.get<dynamic>('/data'), throwsA(isStatus(401)));
      expect(h.server.refreshCalls, 1);
      // First try, refresh, one retry: no loop.
      expect(h.server.requests, hasLength(3));
    });
  });

  group('AuthTokens', () {
    test('reads the usual response shapes', () {
      expect(
        AuthTokens.fromJson({'access_token': 'a', 'refresh_token': 'r'}),
        const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      );
      expect(
        AuthTokens.fromJson({
          'data': {'accessToken': 'a', 'refreshToken': 'r'},
        }),
        const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      );
      expect(
        AuthTokens.fromJson({'token': 'a'}),
        const AuthTokens(accessToken: 'a'),
      );
      expect(() => AuthTokens.fromJson({'user': {}}), throwsFormatException);
    });

    test('never prints the tokens', () {
      const tokens = AuthTokens(
        accessToken: 'secret-a',
        refreshToken: 'secret-r',
      );
      expect(tokens.toString(), isNot(contains('secret')));
    });

    test('saving only a new access token keeps the refresh token', () async {
      FlutterSecureStorage.setMockInitialValues(Map.of(loggedIn));
      final storage = TokenStorage();
      await storage.save(const AuthTokens(accessToken: 'access-9'));
      expect(await storage.readAccessToken(), 'access-9');
      expect(await storage.readRefreshToken(), 'refresh-1');
    });
  });
}
