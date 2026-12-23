import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';

/// The "الصلاحيات" list on "حسابي": a green check before each line.
class PermissionList extends StatelessWidget {
  const PermissionList({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final ToneColors green = AppTone.success.colors(context);
    final Color text = context.appColors.textOnCard;

    return Column(
      children: [
        for (final String item in items)
          Padding(
            padding: padding(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: green.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: green.foreground,
                  ),
                ),
                AppGaps.horizontalSm,
                Expanded(
                  child: Text(item, style: AppTextStyles.bodyMedium(color: text)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One line of "قبل الاعتماد تأكد من": text and a red checkbox at the end.
class ConfirmCheckTile extends StatelessWidget {
  const ConfirmCheckTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // The whole line is tappable, not only the small box.
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: padding(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMedium(
                  color: context.appColors.textOnCard,
                ),
              ),
            ),
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
          ],
        ),
      ),
    );
  }
}

/// The state of one stage in [StageTimeline].
enum TimelineStepState {
  /// Passed: filled red dot.
  done,

  /// Where the violation is now: filled black dot, bold text.
  current,

  /// Still ahead: empty circle.
  upcoming,
}

@immutable
class TimelineStep {
  const TimelineStep(this.label, this.state);

  final String label;
  final TimelineStepState state;
}

/// "مسار المحضر": the stages of a violation, top to bottom.
class StageTimeline extends StatelessWidget {
  const StageTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final Color brand = AppTone.brand.solid(context);
    final Color dark = AppTone.dark.solid(context);

    return Column(
      children: [
        for (final TimelineStep step in steps)
          Padding(
            padding: padding(vertical: AppSpacing.xs + 2),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: switch (step.state) {
                      TimelineStepState.done => brand,
                      TimelineStepState.current => dark,
                      TimelineStepState.upcoming => null,
                    },
                    border: step.state == TimelineStepState.upcoming
                        ? Border.all(color: dark, width: 2)
                        : null,
                  ),
                ),
                AppGaps.horizontalSm,
                Expanded(
                  child: Text(
                    step.label,
                    style: AppTextStyles.bodyMedium(
                      color: colors.textOnCard,
                      weight: step.state == TimelineStepState.current
                          ? AppFontWeights.bold
                          : AppFontWeights.regular,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
