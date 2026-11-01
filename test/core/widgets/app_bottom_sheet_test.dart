import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

const Size screen = Size(400, 800);

/// Pumps a page with an "open" button that shows [child] in the app sheet.
Future<void> openSheet(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  showAppBottomSheet<void>(context: context, child: child),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Widget box(double height) => SizedBox(
  key: const Key('child'),
  height: height,
  child: const ColoredBox(color: Colors.grey),
);

Widget longList() => Column(
  key: const Key('child'),
  children: [for (int i = 0; i < 40; i++) ListTile(title: Text('item $i'))],
);

double sheetHeight(WidgetTester tester) =>
    tester.getSize(find.byType(BottomSheet)).height;

void main() {
  testWidgets('Short child: sheet is as tall as the child', (tester) async {
    await openSheet(tester, box(200));
    // Child + drag handle + bottom padding, nowhere near the screen height.
    expect(sheetHeight(tester), inInclusiveRange(200, 300));
  });

  testWidgets('Half-screen child: sheet takes about half', (tester) async {
    await openSheet(tester, box(400));
    expect(sheetHeight(tester), inInclusiveRange(400, 500));
  });

  testWidgets('Child taller than the screen: sheet fills it and scrolls', (
    tester,
  ) async {
    await openSheet(tester, longList());
    expect(sheetHeight(tester), screen.height);
    expect(find.text('item 39').hitTestable(), findsNothing);

    await tester.drag(find.text('item 5'), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('item 0').hitTestable(), findsNothing);
  });

  testWidgets('Child gets the full width of the sheet', (tester) async {
    await openSheet(tester, box(200));
    expect(
      tester.getSize(find.byKey(const Key('child'))).width,
      screen.width - 2 * AppSpacing.md,
    );
  });

  testWidgets('Tapping outside closes it', (tester) async {
    await openSheet(tester, box(200));
    await tester.tapAt(const Offset(200, 50));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Dragging a short sheet down closes it', (tester) async {
    await openSheet(tester, box(200));
    await tester.drag(find.byKey(const Key('child')), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Scrolling a long sheet down past its top closes it', (
    tester,
  ) async {
    await openSheet(tester, longList());
    await tester.drag(find.text('item 3'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Scrolling back up to the top does not close it', (tester) async {
    await openSheet(tester, longList());
    await tester.drag(find.text('item 5'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.drag(find.text('item 10'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });
}
