import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/config/env_config.dart';

/// The config compiled into this test run (dev unless the test is run with
/// --dart-define-from-file).
final EnvConfig compiled = EnvConfig.fromEnvironment();

void main() {
  group('The JSON files', () {
    for (final env in AppEnvironment.values) {
      test('config/${env.name}.json is valid and says ${env.name}', () {
        final Map<String, dynamic> json = jsonDecode(
          File('config/${env.name}.json').readAsStringSync(),
        ) as Map<String, dynamic>;

        final config = EnvConfig.fromValues(
          environment: json['environment'] as String,
          baseUrl: json['baseUrl'] as String,
          tokenStrategy: json['tokenStrategy'] as String,
        );
        expect(config.environment, env);
      });
    }
  });

  group('Parsing', () {
    test('reads both token strategies', () {
      final refresh = EnvConfig.fromValues(
        environment: 'prod',
        baseUrl: 'https://api.test',
        tokenStrategy: 'accessRefresh',
      );
      expect(refresh.isProd, true);
      expect(refresh.usesRefreshToken, true);

      final single = EnvConfig.fromValues(
        environment: 'stage',
        baseUrl: 'https://api.test',
        tokenStrategy: 'single',
      );
      expect(single.isStage, true);
      expect(single.tokenStrategy, TokenStrategy.single);
      expect(single.usesRefreshToken, false);
    });

    test('a wrong value fails and names the key', () {
      expect(
        () => EnvConfig.fromValues(
          environment: 'dev',
          baseUrl: 'https://api.test',
          tokenStrategy: 'access_refresh',
        ),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'key', 'tokenStrategy')
              .having((e) => e.message, 'message', contains('accessRefresh')),
        ),
      );
      expect(
        () => EnvConfig.fromValues(
          environment: 'production',
          baseUrl: 'https://api.test',
          tokenStrategy: 'single',
        ),
        throwsA(
          isA<ArgumentError>().having((e) => e.name, 'key', 'environment'),
        ),
      );
    });
  });

  test('Without --dart-define-from-file the build is dev', () {
    // Run with the flag to check a file end to end, e.g.
    // flutter test test/core/config --dart-define-from-file=config/prod.json
    const bool hasFlag = bool.hasEnvironment('environment');
    if (!hasFlag) expect(compiled.isDev, true);
    expect(compiled, isA<EnvConfig>());
  });

  test('a baseUrl that is not a full URL fails', () {
    expect(
      () => EnvConfig.fromValues(
        environment: 'dev',
        baseUrl: 'api.example.com',
        tokenStrategy: 'single',
      ),
      throwsA(isA<ArgumentError>().having((e) => e.name, 'key', 'baseUrl')),
    );
  });
}
