import 'package:app_location/app_location.dart';
import 'package:app_permissions/app_permissions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/capabilities/location/location_tracking_card.dart';
import 'package:standerd_flutter_application_model/capabilities/location/location_tracking_cubit.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/permissions/permission_flow.dart';

import '../core/widgets/helpers.dart';
import '../helpers/fake_capabilities.dart';

void main() {
  late FakePermissionService permissions;
  late FakeLocationTracker tracker;

  setUp(() async {
    await getIt.reset();
    permissions = FakePermissionService();
    tracker = FakeLocationTracker();
    getIt
      ..registerSingleton<PermissionService>(permissions)
      ..registerSingleton<LocationTracker>(tracker)
      ..registerLazySingleton<LocationTrackingCubit>(
        () => LocationTrackingCubit(tracker),
      );
  });

  tearDown(getIt.reset);

  /// Pumps a button that runs [action] and stores its result.
  Future<List<bool>> pumpAction(
    WidgetTester tester,
    Future<bool> Function(BuildContext context) action,
  ) async {
    final List<bool> results = [];
    await pumpApp(
      tester,
      button('Go', (context) async => results.add(await action(context))),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<bool> askCamera(BuildContext context) => ensurePermission(
    context,
    AppPermission.camera,
    reason: 'To take photos.',
  );

  group('ensurePermission', () {
    testWidgets('already granted: no pop-up', (tester) async {
      permissions.statuses[AppPermission.camera] = PermissionResult.granted;
      final results = await pumpAction(tester, askCamera);
      expect(results, [true]);
      expect(find.byType(AlertDialog), findsNothing);
      expect(permissions.requested, isEmpty);
    });

    testWidgets('explains why first; Continue asks the system', (tester) async {
      final results = await pumpAction(tester, askCamera);
      expect(find.text('Permission needed'), findsOneWidget);
      expect(find.text('To take photos.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(permissions.requested, [AppPermission.camera]);
      expect(results, [true]);
    });

    testWidgets('Not now: the system is never asked', (tester) async {
      final results = await pumpAction(tester, askCamera);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(permissions.requested, isEmpty);
      expect(results, [false]);
    });

    testWidgets('blocked: offers to open Settings', (tester) async {
      permissions.statuses[AppPermission.camera] =
          PermissionResult.permanentlyDenied;
      final results = await pumpAction(tester, askCamera);
      expect(
        find.textContaining('This permission is turned off'),
        findsOneWidget,
      );

      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(permissions.settingsOpened, 1);
      expect(results, [false]);
    });

    testWidgets('"Don\'t ask again" in the system prompt: offers Settings', (
      tester,
    ) async {
      permissions.onRequest = PermissionResult.permanentlyDenied;
      final results = await pumpAction(tester, askCamera);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Open settings'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(results, [false]);
    });
  });

  group('Starting tracking', () {
    testWidgets('asks location, then all the time, then notifications, '
        'then starts', (tester) async {
      final results = await pumpAction(tester, startTrackingFlow);
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      expect(permissions.requested, [
        AppPermission.location,
        AppPermission.locationAlways,
        AppPermission.notification,
      ]);
      expect(tracker.starts, 1);
      expect(results, [true]);
      expect(getIt<LocationTrackingCubit>().state.isRunning, isTrue);
    });

    testWidgets('GPS off: says so and does not start', (tester) async {
      tracker.gpsOn = false;
      final results = await pumpAction(tester, startTrackingFlow);
      expect(find.text('Location is off'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(tracker.starts, 0);
      expect(results, [false]);
    });

    testWidgets('no "all the time": does not start', (tester) async {
      permissions.statuses[AppPermission.location] = PermissionResult.granted;
      final results = await pumpAction(tester, startTrackingFlow);
      expect(find.textContaining('Allow all the time'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(tracker.starts, 0);
      expect(results, [false]);
    });

    testWidgets('battery restrictions: explains, then starts anyway', (
      tester,
    ) async {
      for (final p in AppPermission.values) {
        permissions.statuses[p] = PermissionResult.granted;
      }
      tracker.batteryUnrestricted = false;
      final results = await pumpAction(tester, startTrackingFlow);
      expect(find.textContaining('battery'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(tracker.batteryUnrestricted, isTrue);
      expect(results, [true]);
    });

    testWidgets('the card switch shows the state and stops tracking', (
      tester,
    ) async {
      tracker.running = true;
      await pumpApp(tester, const LocationTrackingCard());
      await tester.pumpAndSettle();
      expect(find.text('Tracking is on'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tracker.running, isFalse);
      expect(find.text('Tracking is off'), findsOneWidget);
    });
  });

  group('LocationBuffer', () {
    Map<String, dynamic> point(int i) => {'latitude': i, 'longitude': i};

    test('sends oldest first and keeps what was not confirmed', () {
      final buffer = LocationBuffer()
        ..add(point(1))
        ..add(point(2))
        ..add(point(3));
      expect(buffer.peek(2), [point(1), point(2)]);
      buffer.confirmSent(2);
      expect(buffer.peek(10), [point(3)]);
    });

    test('drops the oldest beyond maxPoints', () {
      final buffer = LocationBuffer(maxPoints: 3);
      for (int i = 1; i <= 5; i++) {
        buffer.add(point(i));
      }
      expect(buffer.peek(10), [point(3), point(4), point(5)]);
    });

    test('survives a restart through its saved JSON', () {
      final buffer = LocationBuffer()
        ..add(point(1))
        ..add(point(2));
      final restored = LocationBuffer()..restore(buffer.toJsonString());
      expect(restored.peek(10), [point(1), point(2)]);

      expect((LocationBuffer()..restore('not json')).isEmpty, isTrue);
      expect((LocationBuffer()..restore(null)).isEmpty, isTrue);
    });
  });
}
