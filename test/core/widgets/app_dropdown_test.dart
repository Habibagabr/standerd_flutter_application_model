import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

const items = [
  AppDropdownItem(value: 'eg', label: 'Egypt'),
  AppDropdownItem(value: 'sa', label: 'Saudi Arabia'),
  AppDropdownItem(value: 'ae', label: 'United Arab Emirates'),
  AppDropdownItem(value: 'kw', label: 'Kuwait'),
];

Finder option(String label) =>
    find.widgetWithText(MenuItemButton, label).hitTestable();

void main() {
  testWidgets('Typing filters the options and picking one reports it', (
    tester,
  ) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AppDropdown<String>(
              label: 'Country',
              items: items,
              onChanged: (value) => picked = value,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(option('Egypt'), findsOneWidget);
    expect(option('Kuwait'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'arab');
    await tester.pumpAndSettle();
    expect(option('Saudi Arabia'), findsOneWidget);
    expect(option('United Arab Emirates'), findsOneWidget);
    expect(option('Egypt'), findsNothing);
    expect(option('Kuwait'), findsNothing);

    await tester.tap(option('Saudi Arabia'));
    await tester.pumpAndSettle();
    expect(picked, 'sa');
  });
}
