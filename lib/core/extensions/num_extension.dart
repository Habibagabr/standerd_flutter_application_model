import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'date_time_extension.dart' show AppDates;

/// Numbers as the user reads them, in the app's language.
///
/// ```dart
/// 1234.5.toMoney(context)                    // $1,234.50 (AppNumbers.currency)
/// 1234.5.toMoney(context, currency: 'EGP')   // EGP 1,234.50 · ١٬٢٣٤٫٥٠ ج.م.‏
/// 99.0.toMoney(context, decimals: 0)         // $99
/// 1200.toCompact(context)                    // 1.2K · ١٫٢ ألف
/// 1234567.toDecimal(context)                 // 1,234,567
/// 0.25.toPercent(context)                    // 25%
/// ```
///
/// Each method has an `…In(locale)` twin for code without a context.
extension NumX on num {
  /// Money with the currency's symbol: `$1,234.50`. [currency] is an ISO
  /// 4217 code; it defaults to [AppNumbers.currency]. [decimals] defaults to
  /// the currency's own (2 for USD, 0 for JPY, 3 for KWD).
  String toMoney(BuildContext context, {String? currency, int? decimals}) =>
      toMoneyIn(
        AppDates.localeOf(context),
        currency: currency,
        decimals: decimals,
      );

  String toMoneyIn(String locale, {String? currency, int? decimals}) =>
      NumberFormat.simpleCurrency(
        locale: locale,
        name: currency ?? AppNumbers.currency,
        decimalDigits: decimals,
      ).format(this);

  /// Short numbers for counts: `950`, `1.2K`, `3.4M`, `1B`.
  /// Use case: "1.2K followers".
  String toCompact(BuildContext context) =>
      toCompactIn(AppDates.localeOf(context));

  String toCompactIn(String locale) =>
      NumberFormat.compact(locale: locale).format(this);

  /// Grouped digits: `1,234,567`, with up to [decimals] decimals (`3.14`).
  String toDecimal(BuildContext context, {int decimals = 2}) =>
      toDecimalIn(AppDates.localeOf(context), decimals: decimals);

  String toDecimalIn(String locale, {int decimals = 2}) =>
      (NumberFormat.decimalPattern(
        locale,
      )..maximumFractionDigits = decimals).format(this);

  /// A ratio as a percent: `0.25` → `25%`.
  String toPercent(BuildContext context, {int decimals = 0}) =>
      toPercentIn(AppDates.localeOf(context), decimals: decimals);

  String toPercentIn(String locale, {int decimals = 0}) =>
      (NumberFormat.percentPattern(
        locale,
      )..maximumFractionDigits = decimals).format(this);
}

abstract final class AppNumbers {
  /// The app's currency (ISO 4217) when `toMoney` is not given one. Set it
  /// once at startup for apps that sell in another currency.
  static String currency = 'USD';
}
