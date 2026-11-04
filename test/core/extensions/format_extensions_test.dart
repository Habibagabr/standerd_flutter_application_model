import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:standerd_flutter_application_model/core/extensions/extensions.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
  final DateTime now = DateTime(2026, 11, 4, 15, 5);

  setUpAll(() => initializeDateFormatting());
  setUp(() => AppDates.now = () => now);
  tearDown(() {
    AppDates.now = DateTime.now;
    AppNumbers.currency = 'USD';
  });

  group('DateTime: calendar', () {
    test('today / yesterday / tomorrow, across midnight', () {
      expect(DateTime(2026, 11, 4, 0, 1).isToday, isTrue);
      expect(DateTime(2026, 11, 3, 23, 59).isYesterday, isTrue);
      expect(DateTime(2026, 11, 3, 23, 59).isToday, isFalse);
      expect(DateTime(2026, 11, 5).isTomorrow, isTrue);
      expect(DateTime(2026, 1, 1).daysFromToday, -307);
    });

    test('start and end of day and month', () {
      final DateTime d = DateTime(2026, 11, 4, 15, 5, 30);
      expect(d.startOfDay, DateTime(2026, 11, 4));
      expect(d.endOfDay, DateTime(2026, 11, 4, 23, 59, 59, 999, 999));
      expect(d.startOfMonth, DateTime(2026, 11));
    });

    test('a UTC date is compared in local time', () {
      final DateTime utc = DateTime(2026, 11, 4, 12).toUtc();
      expect(utc.isToday, isTrue);
    });
  });

  group('DateTime: UTC / local', () {
    test('server dates: no zone means UTC, read back as local', () {
      final DateTime? d = AppDates.parseServer('2026-11-04 13:05:00');
      expect(d!.isUtc, isFalse);
      expect(d, DateTime.utc(2026, 11, 4, 13, 5).toLocal());
      expect(
        AppDates.parseServer('2026-11-04T15:05:00+02:00'),
        DateTime.utc(2026, 11, 4, 13, 5).toLocal(),
      );
    });

    test('a date-only value is that calendar day', () {
      expect(AppDates.parseServer('2026-11-04'), DateTime(2026, 11, 4));
    });

    test('empty or bad text is null', () {
      expect(AppDates.parseServer(null), isNull);
      expect(AppDates.parseServer(' '), isNull);
      expect(AppDates.parseServer('soon'), isNull);
    });

    test('sent to the server in UTC', () {
      final DateTime local = DateTime.utc(2026, 11, 4, 13, 5).toLocal();
      expect(local.toServerString(), '2026-11-04T13:05:00.000Z');
    });
  });

  group('DateTime: time ago', () {
    String ago(Duration d, [AppLocalizations? tr]) =>
        now.subtract(d).timeAgoIn(tr ?? en, 'en');

    test('English, past and future', () {
      expect(ago(const Duration(seconds: 10)), 'Just now');
      expect(ago(const Duration(minutes: 1)), 'a minute ago');
      expect(ago(const Duration(minutes: 5)), '5 minutes ago');
      expect(ago(const Duration(hours: 1, minutes: 20)), 'an hour ago');
      expect(ago(const Duration(hours: 3)), '3 hours ago');
      expect(ago(const Duration(days: 2)), '2 days ago');
      expect(ago(const Duration(hours: -2)), 'in 2 hours');
      expect(ago(const Duration(days: 30)), 'Oct 5');
      expect(ago(const Duration(days: 400)), 'Sep 30, 2025');
    });

    test('Arabic plurals', () {
      expect(ago(const Duration(hours: 1), ar), 'منذ ساعة');
      expect(ago(const Duration(hours: 2), ar), 'منذ ساعتين');
      expect(ago(const Duration(minutes: 5), ar), contains('دقائق'));
      expect(ago(const Duration(minutes: 15), ar), contains('دقيقة'));
    });
  });

  group('DateTime: list labels (order dates)', () {
    test('time today, then yesterday, then the date', () {
      // intl puts a narrow no-break space before AM.
      expect(DateTime(2026, 11, 4, 9, 30).listLabelIn(en, 'en'), '9:30 AM');
      expect(DateTime(2026, 11, 3, 22).listLabelIn(en, 'en'), 'Yesterday');
      expect(DateTime(2026, 11, 3, 22).listLabelIn(ar, 'ar'), 'أمس');
      expect(DateTime(2026, 11, 1).listLabelIn(en, 'en'), 'Nov 1');
      expect(DateTime(2025, 11, 1).listLabelIn(en, 'en'), 'Nov 1, 2025');
    });

    testWidgets('formats in the app language from context', (tester) async {
      late String en24, arDate;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(alwaysUse24HourFormat: true),
            child: Builder(
              builder: (context) {
                en24 = DateTime(2026, 11, 4, 15, 5).timeText(context);
                return Localizations.override(
                  context: context,
                  locale: const Locale('ar'),
                  child: Builder(
                    builder: (context) {
                      arDate = DateTime(2026, 11, 4).dateText(context);
                      return const SizedBox();
                    },
                  ),
                );
              },
            ),
          ),
        ),
      );
      expect(en24, '15:05');
      expect(arDate, contains('نوفمبر'));
    });
  });

  group('num', () {
    test('money with the default or a given currency', () {
      expect(1234.5.toMoneyIn('en'), r'$1,234.50');
      expect(99.toMoneyIn('en', decimals: 0), r'$99');
      AppNumbers.currency = 'EUR';
      expect(10.toMoneyIn('en'), '€10.00');
      expect(10.toMoneyIn('en', currency: 'JPY'), '¥10');
    });

    test('short numbers: 1.2K followers', () {
      expect(950.toCompactIn('en'), '950');
      expect(1200.toCompactIn('en'), '1.2K');
      expect(3400000.toCompactIn('en'), '3.4M');
      expect(1200.toCompactIn('ar'), contains('ألف'));
    });

    test('decimals and percents', () {
      expect(1234567.toDecimalIn('en'), '1,234,567');
      expect(3.14159.toDecimalIn('en'), '3.14');
      expect(0.25.toPercentIn('en'), '25%');
      expect(0.125.toPercentIn('en', decimals: 1), '12.5%');
    });
  });
}
