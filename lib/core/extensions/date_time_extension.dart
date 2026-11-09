import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Dates as the user reads them, in the app's language.
///
/// ```dart
/// order.createdAt.dateText(context)      // 4 Nov 2026 · ٤ نوفمبر ٢٠٢٦
/// order.createdAt.timeText(context)      // 3:05 PM (or 15:05 on 24 h phones)
/// order.createdAt.timeAgo(context)       // an hour ago · منذ ساعة
/// order.createdAt.listLabel(context)     // 3:05 PM · Yesterday · 2 Nov · 2 Nov 2025
/// order.createdAt.isToday                // true
/// order.createdAt.startOfDay             // 2026-11-04 00:00
/// ```
///
/// Server dates: read with [AppDates.parseServer] (always local), send with
/// [toServerString] (always UTC). Comparisons ([isToday], [isSameDay]…) are
/// done in the user's local time.
extension DateTimeX on DateTime {
  // ── Calendar ──

  DateTime get startOfDay =>
      copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  /// The last microsecond of the day.
  DateTime get endOfDay => copyWith(
    hour: 23,
    minute: 59,
    second: 59,
    millisecond: 999,
    microsecond: 999,
  );

  DateTime get startOfMonth => copyWith(
    day: 1,
    hour: 0,
    minute: 0,
    second: 0,
    millisecond: 0,
    microsecond: 0,
  );

  /// Same calendar day, both read in local time.
  bool isSameDay(DateTime other) {
    final DateTime a = toLocal();
    final DateTime b = other.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool get isToday => isSameDay(AppDates.now());

  bool get isYesterday => isSameDay(_dayFromToday(-1));

  bool get isTomorrow => isSameDay(_dayFromToday(1));

  bool get isThisYear => toLocal().year == AppDates.now().year;

  /// Whole calendar days from today: 0 today, -1 yesterday, 1 tomorrow.
  /// Built from calendar dates, so daylight-saving days count as one.
  int get daysFromToday {
    final DateTime d = toLocal();
    final DateTime n = AppDates.now();
    return DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }

  // ── UTC / local ──

  /// For the API: ISO 8601 in UTC, e.g. `2026-11-04T13:05:00.000Z`.
  String toServerString() => toUtc().toIso8601String();

  // ── Formatting (the app's language) ──

  /// Any [DateFormat] pattern or skeleton in the app's language:
  /// `date.format(context, 'EEEE d MMMM')`.
  String format(BuildContext context, String pattern) =>
      formatIn(AppDates.localeOf(context), pattern);

  /// [format] without a context (tests, isolates): `formatIn('ar', 'yMMMd')`.
  String formatIn(String locale, String pattern) =>
      DateFormat(pattern, locale).format(toLocal());

  /// `4 Nov 2026`.
  String dateText(BuildContext context) =>
      format(context, DateFormat.YEAR_ABBR_MONTH_DAY);

  /// `Wednesday, 4 November 2026`.
  String longDateText(BuildContext context) =>
      format(context, DateFormat.YEAR_MONTH_WEEKDAY_DAY);

  /// `3:05 PM`, or `15:05` when the phone uses 24-hour time.
  String timeText(BuildContext context) => format(
    context,
    MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false
        ? DateFormat.HOUR24_MINUTE
        : DateFormat.HOUR_MINUTE,
  );

  /// `4 Nov 2026, 3:05 PM`.
  String dateTimeText(BuildContext context) =>
      '${dateText(context)}, ${timeText(context)}';

  /// "Just now", "5 minutes ago", "an hour ago", "in 2 days"… up to a week
  /// either way, then the date.
  String timeAgo(BuildContext context) =>
      timeAgoIn(AppLocalizations.of(context), AppDates.localeOf(context));

  /// [timeAgo] without a context.
  String timeAgoIn(AppLocalizations tr, String locale) {
    final Duration diff = AppDates.now().difference(this);
    final bool past = !diff.isNegative;
    final Duration d = diff.abs();

    if (d.inSeconds < 45) return tr.justNow;
    if (d.inMinutes < 60) {
      final int m = d.inMinutes < 1 ? 1 : d.inMinutes;
      return past ? tr.minutesAgo(m) : tr.inMinutes(m);
    }
    if (d.inHours < 24) {
      return past ? tr.hoursAgo(d.inHours) : tr.inHours(d.inHours);
    }
    if (d.inDays < 7) {
      return past ? tr.daysAgo(d.inDays) : tr.inDays(d.inDays);
    }
    return _shortDate(locale);
  }

  /// For dates in a list (orders, messages): the time today, then
  /// "Yesterday" / "Tomorrow", then `2 Nov` this year, then `2 Nov 2025`.
  String listLabel(BuildContext context) {
    if (isToday) return timeText(context);
    return listLabelIn(
      AppLocalizations.of(context),
      AppDates.localeOf(context),
    );
  }

  /// [listLabel] without a context (the time today is `h:mm a`).
  String listLabelIn(AppLocalizations tr, String locale) {
    switch (daysFromToday) {
      case 0:
        return formatIn(locale, DateFormat.HOUR_MINUTE);
      case -1:
        return tr.yesterday;
      case 1:
        return tr.tomorrow;
    }
    return _shortDate(locale);
  }

  String _shortDate(String locale) => formatIn(
    locale,
    isThisYear ? DateFormat.ABBR_MONTH_DAY : DateFormat.YEAR_ABBR_MONTH_DAY,
  );

  static DateTime _dayFromToday(int days) {
    final DateTime n = AppDates.now();
    return DateTime(n.year, n.month, n.day + days);
  }
}

/// Helpers around [DateTimeX].
abstract final class AppDates {
  /// The clock every "is today / ago" check uses. Tests set a fixed one:
  /// `AppDates.now = () => DateTime(2026, 11, 4, 12);`
  static DateTime Function() now = DateTime.now;

  /// The app's language as intl wants it (`en`, `ar`).
  static String localeOf(BuildContext context) =>
      Localizations.localeOf(context).toLanguageTag();

  /// Reads a date from the API in local time. A date without a zone
  /// (`2026-11-04 13:05:00`) is taken as UTC, as servers mostly mean.
  /// Returns null for null, empty or unreadable text.
  static DateTime? parseServer(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final String text = value.trim();
    // A date only (`2026-11-04`) is a calendar day: keep it, no zone shift.
    if (!RegExp(r'[T ]\d').hasMatch(text)) return DateTime.tryParse(text);
    final bool hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text);
    return DateTime.tryParse(hasZone ? text : '${text}Z')?.toLocal();
  }
}
