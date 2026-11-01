import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import 'helpers.dart';

void main() {
  testWidgets('Success snack bar shows title and message, then closes', (
    tester,
  ) async {
    await pumpApp(
      tester,
      button('go', (context) => context.showSuccessSnackBar('Saved')),
    );
    await tester.tap(find.text('go'));
    await pumpFrames(tester);

    expect(find.text('Success'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('Error snack bar shows the error title and icon', (tester) async {
    await pumpApp(
      tester,
      button('go', (context) => context.showErrorSnackBar('Failed')),
    );
    await tester.tap(find.text('go'));
    await pumpFrames(tester);

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('In Arabic the snack bar is right-to-left', (tester) async {
    await pumpApp(
      tester,
      button('go', (context) => context.showSuccessSnackBar('تم الحفظ')),
      locale: const Locale('ar'),
    );
    await tester.tap(find.text('go'));
    await pumpFrames(tester);

    expect(find.text('تم بنجاح'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('تم الحفظ'))),
      TextDirection.rtl,
    );
    // In right-to-left the icon sits to the right of the text.
    expect(
      tester.getCenter(find.byIcon(Icons.check_circle_rounded)).dx,
      greaterThan(tester.getCenter(find.text('تم الحفظ')).dx),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
