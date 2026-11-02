import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/utils/utils.dart';

import '../widgets/helpers.dart';

void main() {
  // testWidgets runs on fake time, so tester.pump(duration) moves timers.
  testWidgets('Runs the first call at once and drops repeats', (tester) async {
    final throttler = Throttler(interval: const Duration(seconds: 1));
    int calls = 0;

    expect(throttler.run(() => calls++), true);
    expect(calls, 1);

    await tester.pump(const Duration(milliseconds: 300));
    expect(throttler.run(() => calls++), false);
    await tester.pump(const Duration(milliseconds: 600));
    expect(throttler.run(() => calls++), false);
    expect(calls, 1);
    expect(throttler.isThrottled, true);
    throttler.dispose();
  });

  testWidgets('Lets a call through again after the interval', (tester) async {
    final throttler = Throttler(interval: const Duration(seconds: 1));
    int calls = 0;

    throttler.run(() => calls++);
    await tester.pump(const Duration(seconds: 1));
    expect(throttler.isThrottled, false);
    throttler.run(() => calls++);
    expect(calls, 2);
    throttler.dispose();
  });

  testWidgets('reset lets the next call through at once', (tester) async {
    final throttler = Throttler();
    int calls = 0;
    throttler.run(() => calls++);
    throttler.reset();
    throttler.run(() => calls++);
    expect(calls, 2);
    throttler.dispose();
  });

  testWidgets('runAsync ignores calls until the work finishes', (tester) async {
    final throttler = Throttler(interval: const Duration(milliseconds: 200));
    int calls = 0;
    Future<void> slowRequest() async {
      calls++;
      await Future<void>.delayed(const Duration(seconds: 2));
    }

    throttler.runAsync(slowRequest);
    // Interval is over, but the request is still running.
    await tester.pump(const Duration(seconds: 1));
    expect(await throttler.runAsync(slowRequest), false);

    await tester.pump(const Duration(seconds: 1));
    expect(throttler.isThrottled, false);
    throttler.runAsync(slowRequest);
    expect(calls, 2);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('runAsync unlocks even when the work fails', (tester) async {
    final throttler = Throttler(interval: const Duration(milliseconds: 100));
    await expectLater(
      throttler.runAsync(() async => throw Exception('server down')),
      throwsException,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(throttler.isThrottled, false);
  });

  testWidgets('A fast double tap on a throttled button runs once', (
    tester,
  ) async {
    final throttler = Throttler();
    int orders = 0;
    await pumpApp(
      tester,
      Center(
        child: ElevatedButton(
          onPressed: () => throttler.run(() => orders++),
          child: const Text('Order'),
        ),
      ),
    );

    await tester.tap(find.text('Order'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Order'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Order'));
    expect(orders, 1);

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Order'));
    expect(orders, 2);
    throttler.dispose();
  });
}
