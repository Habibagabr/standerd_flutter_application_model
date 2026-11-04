import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/theme/app_theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: lightTheme,
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('AppGap', () {
    testWidgets('height in a Column, width in a Row', (tester) async {
      await pump(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGap(16, key: Key('v')),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [AppGap.sm(key: Key('h'))],
            ),
          ],
        ),
      );
      expect(tester.getSize(find.byKey(const Key('v'))), const Size(0, 16));
      expect(tester.getSize(find.byKey(const Key('h'))), const Size(8, 0));
    });

    testWidgets('follows a horizontal list', (tester) async {
      await pump(
        tester,
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [AppGap(24, key: Key('g'))],
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const Key('g'))).width, 24);
    });
  });

  group('AppBadge', () {
    testWidgets('a label, a capped count, nothing for 0', (tester) async {
      await pump(
        tester,
        Column(
          children: [
            const AppBadge('New'),
            const AppBadge.count(150),
            const AppBadge.count(0, key: Key('zero')),
            AppBadge.on(
              child: const Icon(Icons.notifications),
              badge: const AppBadge.count(3),
            ),
          ],
        ),
      );
      expect(find.text('New'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('zero'))), Size.zero);
    });
  });

  group('AppChip', () {
    testWidgets('a filter toggles, a removable one removes', (tester) async {
      bool? selected;
      var removed = false;
      await pump(
        tester,
        Column(
          children: [
            AppChip(label: 'Open', onSelected: (v) => selected = v),
            AppChip(label: 'Red', onDeleted: () => removed = true),
          ],
        ),
      );
      await tester.tap(find.text('Open'));
      expect(selected, isTrue);
      await tester.tap(find.byIcon(Icons.cancel));
      expect(removed, isTrue);
    });
  });

  testWidgets('AppDivider: a line with a label', (tester) async {
    await pump(tester, const AppDivider(label: 'or'));
    expect(find.text('or'), findsOneWidget);
    expect(find.byType(Divider), findsNWidgets(2));
  });

  group('AppNetworkImage', () {
    testWidgets('no url: the fallback, no request, not viewable', (
      tester,
    ) async {
      await pump(
        tester,
        const AppNetworkImage(null, width: 80, height: 80, viewable: true),
      );
      expect(find.byType(AppImageErrorBox), findsOneWidget);
      expect(find.byType(GestureDetector), findsNothing);
      expect(tester.getSize(find.byType(AppNetworkImage)), const Size(80, 80));
    });
  });

  group('AppAvatar', () {
    test('initials: two words, one word, Arabic, empty', () {
      expect(AppAvatar.initialsOf('Sara Ali'), 'SA');
      expect(AppAvatar.initialsOf('  sara  '), 'S');
      expect(AppAvatar.initialsOf('Mohamed Ahmed Hassan'), 'MH');
      expect(AppAvatar.initialsOf('محمد أحمد'), 'مأ');
      expect(AppAvatar.initialsOf(null), '');
    });

    test('the same name always has the same color', () {
      expect(AppAvatar.colorFor('Sara'), AppAvatar.colorFor(' sara '));
      expect(AppAvatar.colorFor('Sara'), isNot(AppAvatar.colorFor('Omar')));
    });

    testWidgets('initials without a photo, an icon without a name', (
      tester,
    ) async {
      await pump(
        tester,
        const Column(
          children: [
            AppAvatar(name: 'Sara Ali', size: 72),
            AppAvatar(),
          ],
        ),
      );
      expect(find.text('SA'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(tester.getSize(find.byType(AppAvatar).first), const Size(72, 72));
    });
  });
}
