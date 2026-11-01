import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

/// Pumps [child] inside a themed, localized app like the real one.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
}) => tester.pumpWidget(
  ToastificationWrapper(
    child: MaterialApp(
      theme: lightTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  ),
);

/// A button labelled [label] that runs [onPressed] with a context in the app.
Widget button(String label, void Function(BuildContext context) onPressed) =>
    Builder(
      builder: (context) => Center(
        child: ElevatedButton(
          onPressed: () => onPressed(context),
          child: Text(label),
        ),
      ),
    );

/// Runs frame by frame for [duration]: toasts need a few frames to appear.
Future<void> pumpFrames(
  WidgetTester tester, [
  Duration duration = const Duration(milliseconds: 600),
]) async {
  const Duration frame = Duration(milliseconds: 100);
  for (Duration t = Duration.zero; t < duration; t += frame) {
    await tester.pump(frame);
  }
}
