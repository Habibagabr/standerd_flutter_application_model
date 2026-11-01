import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import 'helpers.dart';

void main() {
  testWidgets('Loading shows a spinner and its message', (tester) async {
    await pumpApp(tester, const AppLoading(message: 'Loading...'));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);
  });

  testWidgets('Loading overlay blocks taps on what is under it', (
    tester,
  ) async {
    int taps = 0;
    await pumpApp(
      tester,
      AppLoadingOverlay(
        isLoading: true,
        child: Center(
          child: ElevatedButton(
            onPressed: () => taps++,
            child: const Text('under'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('under'), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('Network error shows its texts and Retry calls back', (
    tester,
  ) async {
    int retries = 0;
    await pumpApp(
      tester,
      AppStateView(type: NetworkErrorState(onRetry: () => retries++)),
    );
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('Empty state has no button and takes a custom message', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppStateView(type: EmptyState(message: 'No orders yet')),
    );
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('Unauthorized offers Login', (tester) async {
    await pumpApp(
      tester,
      AppStateView(type: UnauthorizedState(onLogin: () {})),
    );
    expect(find.text('Session expired'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('A state can replace its title, message and button text', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AppStateView(
        type: ServerErrorState(
          title: 'Payment failed',
          message: 'Card declined',
          onRetry: () {},
        ),
        actionLabel: 'Try another card',
      ),
    );
    expect(find.text('Payment failed'), findsOneWidget);
    expect(find.text('Card declined'), findsOneWidget);
    expect(find.text('Try another card'), findsOneWidget);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('Texts follow the language', (tester) async {
    await pumpApp(
      tester,
      const AppStateView(type: NoResultsState()),
      locale: const Locale('ar'),
    );
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('Builder shows the right widget for each status', (tester) async {
    Future<void> show(AppViewStatus status) => pumpApp(
      tester,
      AppStateBuilder(
        status: status,
        onRetry: () {},
        onSuccess: (_) => const Text('content'),
      ),
    );

    await show(AppViewStatus.loading);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await show(AppViewStatus.success);
    expect(find.text('content'), findsOneWidget);

    await show(AppViewStatus.serverError);
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await show(AppViewStatus.timeout);
    expect(find.text('Taking too long'), findsOneWidget);
  });

  testWidgets('State view fits in a short box without overflowing', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: SizedBox(
          height: 150,
          child: AppStateView(type: ServerErrorState()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
