import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/firebase/firebase.dart';
import 'package:standerd_flutter_application_model/core/error/reporting/error_reporter.dart';

import '../error/global_error_handler_test.dart' show RecordingReporter;

/// A module that only records that it started (or fails, if told to).
class FakeModule implements FirebaseModule {
  FakeModule(this.name, this._enabled, {this.fails = false});

  @override
  final String name;
  final bool Function(FirebaseConfig config) _enabled;
  final bool fails;
  int starts = 0;

  @override
  bool isEnabled(FirebaseConfig config) => _enabled(config);

  @override
  Future<void> initialize() async {
    starts++;
    if (fails) throw StateError('$name failed');
  }
}

class PushFake extends FakeModule {
  PushFake() : super('push', (c) => c.pushNotificationsEnabled);
}

class CrashFake extends FakeModule {
  CrashFake({super.fails}) : super('crash', (c) => c.crashReportingEnabled);
}

const FirebaseConfig everythingOn = FirebaseConfig(
  enabled: true,
  pushNotifications: true,
  crashReporting: true,
  projectId: 'demo-project',
  messagingSenderId: '123',
  androidApiKey: 'android-key',
  androidAppId: '1:123:android:abc',
  iosApiKey: 'ios-key',
  iosAppId: '1:123:ios:abc',
  iosBundleId: 'com.example.app',
);

class Setup {
  Setup(FirebaseConfig config, {bool appFails = false, bool crashFails = false})
    : crash = CrashFake(fails: crashFails) {
    service = AppFirebaseService(
      config: config,
      reporter: reporter,
      modules: [crash, push],
      initializeApp: (options) async {
        appInits.add(options);
        if (appFails) throw StateError('no google services');
      },
    );
  }

  final RecordingReporter reporter = RecordingReporter();
  final CrashFake crash;
  final PushFake push = PushFake();
  final List<FirebaseOptions?> appInits = [];
  late final AppFirebaseService service;
}

void main() {
  test('firebaseEnabled false: no Firebase code runs at all', () async {
    final s = Setup(
      const FirebaseConfig(pushNotifications: true, crashReporting: true),
    );
    await s.service.initialize();

    expect(s.appInits, isEmpty);
    expect(s.crash.starts + s.push.starts, 0);
    expect(s.service.isReady, isFalse);
    expect(s.service.module<PushFake>(), isNull);
  });

  test('only the services switched on start, in list order', () async {
    final s = Setup(
      const FirebaseConfig(enabled: true, pushNotifications: true),
    );
    await s.service.initialize();

    expect(s.service.isReady, isTrue);
    expect(s.service.startedModules, ['push']);
    expect(s.service.module<PushFake>(), same(s.push));
    expect(s.service.module<CrashFake>(), isNull);
  });

  test('a service that fails is reported; the others still start', () async {
    final s = Setup(everythingOn, crashFails: true);
    await s.service.initialize();

    expect(s.service.startedModules, ['push']);
    expect(s.reporter.errors.single.reason, 'Firebase module crash');
  });

  test('Firebase failing to start is reported and the app goes on', () async {
    final s = Setup(everythingOn, appFails: true);
    await s.service.initialize();

    expect(s.service.isReady, isFalse);
    expect(s.service.startedModules, isEmpty);
    expect(s.reporter.errors.single.reason, 'Firebase.initializeApp');
  });

  test('initialize runs once', () async {
    final s = Setup(everythingOn);
    await Future.wait([s.service.initialize(), s.service.initialize()]);
    await s.service.initialize();
    expect(s.appInits, hasLength(1));
    expect(s.push.starts, 1);
  });

  group('Firebase options', () {
    test('taken from the config for the platform', () {
      final android = AppFirebaseService.optionsFor(everythingOn)!;
      expect(android.appId, '1:123:android:abc');
      expect(android.apiKey, 'android-key');
      expect(android.iosBundleId, isNull);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final ios = AppFirebaseService.optionsFor(everythingOn)!;
        expect(ios.appId, '1:123:ios:abc');
        expect(ios.iosBundleId, 'com.example.app');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    test('no project id: null, so the native files are used', () {
      expect(
        AppFirebaseService.optionsFor(const FirebaseConfig(enabled: true)),
        isNull,
      );
    });
  });

  group('FirebaseConfig', () {
    test('firebaseEnabled is the master switch', () {
      const off = FirebaseConfig(pushNotifications: true, crashReporting: true);
      expect(off.pushNotificationsEnabled, isFalse);
      expect(off.crashReportingEnabled, isFalse);
      expect(everythingOn.pushNotificationsEnabled, isTrue);
      expect(everythingOn.crashReportingEnabled, isTrue);
    });

    test('the real modules follow their own flag', () {
      const pushOnly = FirebaseConfig(enabled: true, pushNotifications: true);
      expect(PushNotificationsModule().isEnabled(pushOnly), isTrue);
      expect(
        CrashReportingModule(appReporter: AppErrorReporter())
            .isEnabled(pushOnly),
        isFalse,
      );
    });

    test('every config file has the Firebase keys', () {
      for (final env in AppEnvironment.values) {
        final Map<String, dynamic> json = jsonDecode(
          File('config/${env.name}.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        for (final key in [
          'firebaseEnabled',
          'pushNotificationsEnabled',
          'crashReportingEnabled',
          'firebaseProjectId',
        ]) {
          expect(json, contains(key), reason: '${env.name}.json: $key');
        }
        expect(FirebaseConfig.fromJson(json), isA<FirebaseConfig>());
      }
    });

    test('toString never shows the keys', () {
      expect(everythingOn.toString(), isNot(contains('android-key')));
    });
  });
}
