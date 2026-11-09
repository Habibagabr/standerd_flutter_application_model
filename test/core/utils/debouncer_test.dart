import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/utils/utils.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import '../widgets/helpers.dart';

void main() {
  group('Debouncer', () {
    // testWidgets runs on fake time, so tester.pump(duration) moves timers.
    testWidgets('Runs only the last call, once calls stop', (tester) async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 500));
      final calls = <String>[];

      debouncer.run(() => calls.add('a'));
      await tester.pump(const Duration(milliseconds: 200));
      debouncer.run(() => calls.add('ab'));
      await tester.pump(const Duration(milliseconds: 200));
      debouncer.run(() => calls.add('abc'));
      expect(debouncer.isPending, true);

      await tester.pump(const Duration(milliseconds: 499));
      expect(calls, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(calls, ['abc']);
      expect(debouncer.isPending, false);
    });

    testWidgets('cancel drops the waiting call', (tester) async {
      final debouncer = Debouncer();
      int calls = 0;
      debouncer.run(() => calls++);
      debouncer.cancel();
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 0);
    });

    testWidgets('flush runs now and drops the waiting call', (tester) async {
      final debouncer = Debouncer();
      final calls = <String>[];
      debouncer.run(() => calls.add('waiting'));
      debouncer.flush(() => calls.add('now'));
      await tester.pump(const Duration(seconds: 1));
      expect(calls, ['now']);
    });
  });

  group('AppTextField debounce', () {
    testWidgets('onDebouncedChanged gets the text once typing stops', (
      tester,
    ) async {
      final searches = <String>[];
      final changes = <String>[];
      await pumpApp(
        tester,
        AppTextField(onChanged: changes.add, onDebouncedChanged: searches.add),
      );

      for (final text in ['f', 'fl', 'flu', 'flut']) {
        await tester.enterText(find.byType(TextFormField), text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(changes, ['f', 'fl', 'flu', 'flut']);
      expect(searches, isEmpty);

      await tester.pump(const Duration(milliseconds: 500));
      expect(searches, ['flut']);
    });

    testWidgets('Pressing search on the keyboard runs it at once', (
      tester,
    ) async {
      final searches = <String>[];
      await pumpApp(tester, AppTextField(onDebouncedChanged: searches.add));

      await tester.enterText(find.byType(TextFormField), 'flutter');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(searches, ['flutter']);

      await tester.pump(const Duration(seconds: 1));
      expect(searches, ['flutter']);
    });

    testWidgets('Nothing runs after the field is gone', (tester) async {
      final searches = <String>[];
      await pumpApp(tester, AppTextField(onDebouncedChanged: searches.add));
      await tester.enterText(find.byType(TextFormField), 'flutter');

      await pumpApp(tester, const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(searches, isEmpty);
    });
  });
}
