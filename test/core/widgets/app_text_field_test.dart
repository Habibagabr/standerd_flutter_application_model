import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

Future<void> pumpField(WidgetTester tester, Widget field) => tester.pumpWidget(
  MaterialApp(
    theme: lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: field),
    ),
  ),
);

bool isObscured(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).obscureText;

void main() {
  testWidgets('Shows label and passes typing to controller', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;
    await pumpField(
      tester,
      AppTextField(
        label: 'Email',
        controller: controller,
        onChanged: (value) => changed = value,
      ),
    );

    expect(find.text('Email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'a@b.com');
    expect(controller.text, 'a@b.com');
    expect(changed, 'a@b.com');
    expect(isObscured(tester), false);
  });

  testWidgets('Password is hidden and the eye button toggles it', (
    tester,
  ) async {
    await pumpField(
      tester,
      const AppTextField(label: 'Password', isPassword: true),
    );

    expect(isObscured(tester), true);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(isObscured(tester), false);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(isObscured(tester), true);
  });

  testWidgets('Validator error shows while typing and clears when valid', (
    tester,
  ) async {
    await pumpField(
      tester,
      AppTextField(
        label: 'Email',
        validator: (value) =>
            (value ?? '').contains('@') ? null : 'Enter a valid email',
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'a@b.com');
    await tester.pump();
    expect(find.text('Enter a valid email'), findsNothing);
  });

  testWidgets('Validates on Form.validate() before any typing', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpField(
      tester,
      Form(
        key: formKey,
        child: AppTextField(
          validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
        ),
      ),
    );

    expect(formKey.currentState!.validate(), false);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
  });
}
