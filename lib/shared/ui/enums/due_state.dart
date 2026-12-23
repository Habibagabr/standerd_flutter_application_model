import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../tokens/app_tone.dart';

/// How much time a task has left: "متأخرة يومين", "باقي اليوم",
/// "متبق 3 أيام". Not an enum because it carries a number of days.
///
/// ```dart
/// StatusPill(status: DueState.fromDays(-2))  // متأخرة يومين (red)
/// StatusPill(status: DueState.fromDays(0))   // باقي اليوم (amber)
/// StatusPill(status: DueState.fromDays(9))   // متبق 9 أيام (green)
/// ```
@immutable
sealed class DueState implements ToneLabel {
  const DueState();

  /// [daysLeft] < 0 is late by that many days; 0 is due today.
  factory DueState.fromDays(int daysLeft) {
    if (daysLeft < 0) return DueOverdue(-daysLeft);
    if (daysLeft == 0) return const DueToday();
    return DueRemaining(daysLeft);
  }

  /// Few days left are amber, more are green.
  static const int comfortableDays = 3;
}

final class DueOverdue extends DueState {
  const DueOverdue(this.days);

  final int days;

  @override
  AppTone get tone => AppTone.danger;

  @override
  String label(AppLocalizations tr) => tr.dueOverdue(days);
}

final class DueToday extends DueState {
  const DueToday();

  @override
  AppTone get tone => AppTone.warning;

  @override
  String label(AppLocalizations tr) => tr.dueToday;
}

final class DueRemaining extends DueState {
  const DueRemaining(this.days);

  final int days;

  @override
  AppTone get tone =>
      days < DueState.comfortableDays ? AppTone.warning : AppTone.success;

  @override
  String label(AppLocalizations tr) => tr.dueRemaining(days);
}
