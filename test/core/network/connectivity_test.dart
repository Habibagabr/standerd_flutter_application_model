import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/cubits/connectivity_cubit/connectivity_cubit.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/connectivity_banner.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

import '../../helpers/fake_connectivity.dart';

/// Answers each probe URL with a status, or fails it like a dead network.
class ProbeServer implements HttpClientAdapter {
  ProbeServer(this.answers);

  /// URL → status code; null means the connection fails.
  final Map<String, int?> answers;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final int? status = answers[options.uri.toString()];
    if (status == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'no route to host',
      );
    }
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

const List<String> probes = ['https://a.test', 'https://b.test'];

HttpInternetChecker checkerWith(Map<String, int?> answers) =>
    HttpInternetChecker(
      probeUrls: probes,
      dio: Dio(BaseOptions(validateStatus: (s) => s != null && s < 400))
        ..httpClientAdapter = ProbeServer(answers),
    );

ConnectivityCubit cubitWith(FakeInternetChecker checker, FakeNetwork network) =>
    ConnectivityCubit(
      checker: checker,
      networkChanges: network.changes,
      onlineInterval: const Duration(milliseconds: 40),
      offlineInterval: const Duration(milliseconds: 20),
    );

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  group('HttpInternetChecker', () {
    test('online when any server answers', () async {
      expect(
        await checkerWith({'https://a.test': null, 'https://b.test': 204})
            .hasInternet(),
        isTrue,
      );
    });

    test('offline when every server fails (Wi-Fi with no internet)', () async {
      expect(
        await checkerWith({'https://a.test': null, 'https://b.test': null})
            .hasInternet(),
        isFalse,
      );
    });

    test('an error page (500) does not count as online', () async {
      expect(
        await checkerWith({'https://a.test': 500, 'https://b.test': null})
            .hasInternet(),
        isFalse,
      );
    });
  });

  group('ConnectivityCubit', () {
    late FakeInternetChecker checker;
    late FakeNetwork network;
    late ConnectivityCubit cubit;

    setUp(() {
      checker = FakeInternetChecker();
      network = FakeNetwork();
      cubit = cubitWith(checker, network);
    });

    tearDown(() => cubit.close());

    test('starts connected and checks for real on start', () async {
      expect(cubit.state, InternetStatus.connected);
      checker.online = false;
      cubit.start();
      await settle();
      expect(cubit.state, InternetStatus.disconnected);
    });

    test('Wi-Fi switched off: offline at once, no request', () async {
      cubit.start();
      await settle();
      final int calls = checker.calls;

      network.none();
      await settle();
      expect(cubit.state, InternetStatus.disconnected);
      expect(checker.calls, calls);
    });

    test('Wi-Fi on but no internet: offline after the real check', () async {
      cubit.start();
      await settle();
      checker.online = false;

      network.wifi();
      await settle();
      expect(cubit.state, InternetStatus.disconnected);
    });

    test('internet back with no network event: online by itself', () async {
      checker.online = false;
      cubit.start();
      await settle();
      expect(cubit.state, InternetStatus.disconnected);

      // The router got internet again; Wi-Fi itself never changed.
      checker.online = true;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(cubit.state, InternetStatus.connected);
    });

    test('internet lost while Wi-Fi stays on: noticed by itself', () async {
      cubit.start();
      await settle();
      checker.online = false;
      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(cubit.state, InternetStatus.disconnected);
    });

    test('checks at the same time share one request', () async {
      final results = await Future.wait([
        cubit.check(),
        cubit.check(),
        cubit.check(),
      ]);
      expect(results, [true, true, true]);
      expect(checker.calls, 1);
    });

    test('stop() stops the timed checks', () async {
      cubit.start();
      await settle();
      cubit.stop();
      final int calls = checker.calls;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(checker.calls, calls);
    });
  });

  test('ConnectivityInterceptor: a connection error re-checks', () async {
    int rechecks = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = ProbeServer({})
      ..interceptors.add(
        ConnectivityInterceptor(onConnectionError: () => rechecks++),
      );
    await expectLater(dio.get<dynamic>('/data'), throwsA(isA<DioException>()));
    expect(rechecks, 1);
  });

  group('ConnectivityBanner', () {
    late FakeInternetChecker checker;
    late FakeNetwork network;
    late ConnectivityCubit cubit;

    Future<void> pumpBanner(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => ConnectivityBanner(child: child!),
            home: Scaffold(appBar: AppBar(title: const Text('Page'))),
          ),
        ),
      );
      await tester.pump();
    }

    setUp(() {
      checker = FakeInternetChecker();
      network = FakeNetwork();
      cubit = ConnectivityCubit(
        checker: checker,
        networkChanges: network.changes,
      );
    });

    testWidgets('hidden while online', (tester) async {
      await pumpBanner(tester);
      expect(find.byType(OfflineBar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('shows on top when offline, hides once back', (tester) async {
      await pumpBanner(tester);

      network.none();
      await tester.pumpAndSettle();
      expect(find.text('No internet connection'), findsOneWidget);
      // Above the screen, not covering its app bar.
      expect(
        tester.getBottomLeft(find.byType(OfflineBar)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(AppBar)).dy),
      );

      // Wi-Fi back: the real check passes and the bar goes, untouched.
      network.wifi();
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBar), findsNothing);

      // Drop the tree so the cubit stops its timers.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('comes back by the timed check alone', (tester) async {
      checker.online = false;
      await pumpBanner(tester);
      await tester.pump();
      expect(find.byType(OfflineBar), findsOneWidget);

      checker.online = true;
      await tester.pump(cubit.offlineInterval);
      await tester.pump();
      expect(find.byType(OfflineBar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
