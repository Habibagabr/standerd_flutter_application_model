import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import 'helpers.dart';

/// Opens the dialog; the returned list receives its result when it closes.
Future<List<bool>> openDialog(
  WidgetTester tester, {
  Future<void> Function()? onOk,
}) async {
  final results = <bool>[];
  await pumpApp(
    tester,
    button('open', (context) async {
      results.add(
        await showAppDialog(
          context: context,
          title: 'Save changes?',
          body: const Text('Body I provide'),
          onOk: onOk,
        ),
      );
    }),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('Shows the given title, body and OK / Cancel', (tester) async {
    await openDialog(tester);
    expect(find.text('Save changes?'), findsOneWidget);
    expect(find.text('Body I provide'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('OK closes it and returns true', (tester) async {
    final results = await openDialog(tester);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(results, [true]);
  });

  testWidgets('Cancel closes it and returns false', (tester) async {
    final results = await openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(results, [false]);
  });

  testWidgets('Tapping outside returns false', (tester) async {
    final results = await openDialog(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('OK waits for onOk with a spinner, then closes', (tester) async {
    final results = await openDialog(
      tester,
      onOk: () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(AppDialog), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(results, [true]);
  });

  testWidgets('When onOk fails the dialog stays open', (tester) async {
    final results = await openDialog(
      tester,
      onOk: () async => throw Exception('server down'),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(results, isEmpty);
  });
}
