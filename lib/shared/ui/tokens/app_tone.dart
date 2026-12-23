import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../l10n/app_localizations.dart';

/// The meaning of a color, not the color itself. Every status pill, KPI
/// number, notice and tag in the field app picks a tone; the tone picks the
/// colors for light and dark mode in ONE place ([AppToneColors]).
///
/// Change how "warning" looks here and every pill, KPI and notice that says
/// "warning" follows.
enum AppTone {
  /// HTS red: the main brand accent (e.g. "خلسات" KPI, selected pill).
  brand,

  /// Grey: nothing to act on (e.g. "مسودة").
  neutral,

  /// Black / white: strong labels (e.g. the role pill on the profile).
  dark,

  /// Green: done, paid, reconciled.
  success,

  /// Amber: waiting, needs attention soon.
  warning,

  /// Blue: informative / in a normal stage (e.g. "الإنذار الأول").
  info,

  /// Red: late, rejected, returned.
  danger,
}

/// The three colors a toned element needs.
@immutable
class ToneColors {
  const ToneColors({
    required this.foreground,
    required this.background,
    required this.border,
  });

  /// Text and icon color.
  final Color foreground;

  /// The soft fill behind the text.
  final Color background;

  /// The outline (for highlighted cards and pills).
  final Color border;
}

extension AppToneColors on AppTone {
  /// The colors of this tone for the current theme (light or dark).
  ToneColors colors(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color base = _base(dark);

    if (this == AppTone.dark) {
      return ToneColors(
        foreground: dark ? AppPalette.charcoal : AppPalette.white,
        background: dark ? AppPalette.greyLight : AppPalette.nearBlack,
        border: dark ? AppPalette.greyLight : AppPalette.nearBlack,
      );
    }
    return ToneColors(
      foreground: base,
      background: base.withValues(alpha: dark ? 0.22 : 0.12),
      border: base.withValues(alpha: 0.45),
    );
  }

  /// The plain color of the tone, e.g. for a KPI number.
  Color solid(BuildContext context) => colors(context).foreground;

  Color _base(bool dark) => switch (this) {
    AppTone.brand => dark ? AppPalette.salmon : AppPalette.red,
    AppTone.neutral => dark ? AppPalette.greyMedium : AppPalette.greyText,
    AppTone.dark => dark ? AppPalette.greyLight : AppPalette.nearBlack,
    AppTone.success => dark ? AppPalette.greenBright : AppPalette.green,
    AppTone.warning => dark ? AppPalette.orangeLight : AppPalette.orange,
    AppTone.info => AppPalette.blue,
    AppTone.danger => dark ? AppPalette.errorRedSoft : AppPalette.errorRed,
  };
}

/// Anything that shows as a colored, translated label: every status enum
/// implements it, so ONE widget (`StatusPill`) can show any of them.
///
/// ```dart
/// StatusPill(status: ViolationStageLabel(ViolationStage.draft))
/// StatusPill(status: TaskStatus.assigned)
/// StatusPill(status: DueState.fromDays(-2))   // متأخرة يومين
/// ```
abstract interface class ToneLabel {
  AppTone get tone;

  String label(AppLocalizations tr);
}
