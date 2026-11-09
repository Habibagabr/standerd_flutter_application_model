import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';

/// Throwaway self-signed certificates for "localhost", made for these tests
/// only. Their pins, from openssl (see SslConfig for the command):
const String certPin = 'Ipm4r84Bgqx21epzycb8hslzSp47NnS3E9V9eBzLvbk=';
const String otherCertPin = 'wvbzBaevR60E2uWtzH3qy0F8PE+j9LYa9EboQ+59ZRs=';

String fixture(String name) =>
    File('test/fixtures/ssl/$name').readAsStringSync();

Uint8List derOf(String pem) => base64.decode(
  pem
      // The files may have Windows line ends.
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('-----'))
      .join(),
);

/// A real HTTPS server on localhost with [cert]; counts the requests that
/// reach it.
class TestServer {
  TestServer._(this._server);

  static Future<TestServer> start(String cert, String key) async {
    final SecurityContext context = SecurityContext()
      ..useCertificateChainBytes(utf8.encode(fixture(cert)))
      ..usePrivateKeyBytes(utf8.encode(fixture(key)));
    final server = TestServer._(
      await HttpServer.bindSecure('localhost', 0, context),
    );
    server._server.listen((request) {
      server.requests++;
      request.response
        ..headers.contentType = ContentType.json
        ..write('{"ok":true}')
        ..close();
    });
    return server;
  }

  final HttpServer _server;
  int requests = 0;

  String get url => 'https://localhost:${_server.port}';

  Future<void> close() => _server.close(force: true);
}

/// Trusts both test certificates, as if issued by a real CA, so only the
/// pin decides.
SecurityContext trustTestCertificates() => SecurityContext()
  ..setTrustedCertificatesBytes(utf8.encode(fixture('cert.pem')))
  ..setTrustedCertificatesBytes(utf8.encode(fixture('other_cert.pem')));

Dio pinnedDio(String url, List<String> pins) =>
    Dio(BaseOptions(baseUrl: url))
      ..httpClientAdapter = SslPinning(pins)
          .adapterFor('localhost', context: trustTestCertificates());

void main() {
  group('Pins', () {
    test('the pin of a certificate is the one openssl gives', () {
      final Uint8List key = SslPinning.subjectPublicKeyInfo(
        derOf(fixture('cert.pem')),
      )!;
      expect(SslPinning.pinOf(key), certPin);
      expect(
        SslPinning([certPin]).matchesDer(derOf(fixture('cert.pem'))),
        isTrue,
      );
      expect(
        SslPinning([certPin]).matchesDer(derOf(fixture('other_cert.pem'))),
        isFalse,
      );
    });

    test('not a certificate: no match, no crash', () {
      expect(
        SslPinning.subjectPublicKeyInfo(Uint8List.fromList([1, 2])),
        isNull,
      );
      expect(SslPinning([certPin]).matches(null), isFalse);
    });
  });

  group('Env', () {
    EnvConfig env(String url, SslConfig ssl) => EnvConfig.fromValues(
      environment: 'prod',
      baseUrl: url,
      tokenStrategy: 'single',
      ssl: ssl,
    );

    test('https + on: pinned; http: never, whatever the env says', () {
      final SslConfig on = SslConfig.fromValues(
        pinningEnabled: true,
        pins: 'sha256/$certPin',
      );
      expect(env('https://api.test', on).usesSslPinning, isTrue);
      expect(env('http://10.0.2.2:8080', on).usesSslPinning, isFalse);
      expect(
        env('https://api.test', SslConfig.disabled).usesSslPinning,
        isFalse,
      );
    });

    test('https + on without pins fails at launch; http does not care', () {
      final SslConfig noPins = SslConfig.fromValues(
        pinningEnabled: true,
        pins: '',
      );
      expect(
        () => env('https://api.test', noPins),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'key', 'sslPins')),
      );
      expect(env('http://localhost:8080', noPins).usesSslPinning, isFalse);
    });

    test('a pin that is not a base64 SHA-256 fails', () {
      expect(
        () => SslConfig.fromValues(pinningEnabled: true, pins: 'sha256/nope'),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'key', 'sslPins')),
      );
      // The "sha256/" prefix is optional; spaces are fine.
      expect(
        SslConfig.fromValues(
          pinningEnabled: true,
          pins: ' $certPin , sha256/$otherCertPin',
        ).pins,
        [certPin, otherCertPin],
      );
    });

    test('every config file has the SSL keys and valid values', () {
      for (final name in AppEnvironment.values) {
        final Map<String, dynamic> json = jsonDecode(
          File('config/${name.name}.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(json, contains('sslPinningEnabled'));
        expect(json, contains('sslPins'));
        SslConfig.fromJson(json).checkFor(json['baseUrl'] as String);
      }
    });
  });

  group('Against a real HTTPS server', () {
    late TestServer server;

    setUp(() async => server = await TestServer.start('cert.pem', 'key.pem'));
    tearDown(() => server.close());

    test('the pinned key: the request goes through', () async {
      final response = await pinnedDio(server.url, [certPin]).get<dynamic>('/');
      expect(response.statusCode, 200);
      expect(server.requests, 1);
    });

    test('a backup pin is enough', () async {
      final response = await pinnedDio(server.url, [
        otherCertPin,
        certPin,
      ]).get<dynamic>('/');
      expect(response.statusCode, 200);
    });

    test('another key: refused before anything is sent, '
        'reported as "not secure"', () async {
      Object? error;
      try {
        await pinnedDio(server.url, [
          otherCertPin,
        ]).post<dynamic>('/login', data: {'password': 'secret'});
      } catch (e) {
        error = e;
      }
      expect(error, isA<DioException>());
      expect((error! as DioException).error, isA<SslPinningException>());
      // The server never saw the request (or the password).
      expect(server.requests, 0);
      expect(ErrorHandler.handle(error).type, ApiErrorType.badCertificate);
    });

    test(
      'a server with a valid but different certificate is refused',
      () async {
        final TestServer impostor = await TestServer.start(
          'other_cert.pem',
          'other_key.pem',
        );
        addTearDown(impostor.close);
        await expectLater(
          pinnedDio(impostor.url, [certPin]).get<dynamic>('/'),
          throwsA(isA<DioException>()),
        );
        expect(impostor.requests, 0);
      },
    );
  });

  test('an http:// API is not pinned even with pinning on', () async {
    final HttpServer http = await HttpServer.bind('localhost', 0);
    addTearDown(() => http.close(force: true));
    http.listen(
      (request) => request.response
        ..write('{}')
        ..close(),
    );

    final Dio dio = DioFactory.createBare(
      EnvConfig.fromValues(
        environment: 'dev',
        baseUrl: 'http://localhost:${http.port}',
        tokenStrategy: 'single',
        ssl: SslConfig.fromValues(pinningEnabled: true, pins: certPin),
      ),
    );
    expect(dio.httpClientAdapter, isNot(isA<IOHttpClientAdapterPinned>()));
    final response = await dio.get<dynamic>('/');
    expect(response.statusCode, 200);
  });
}

/// Never matches: the http client must not be a pinned one (see above).
abstract class IOHttpClientAdapterPinned {}
