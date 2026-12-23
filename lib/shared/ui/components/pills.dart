import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';

/// The size of a pill.
enum PillSize {
  /// Status on a list tile ("مسودة", "تم التصالح").
  regular,

  /// Tags next to a field label ("يلزم اشتراك", "النوع 9").
  small,
}

/// A rounded, softly colored label. The base of every status / tag pill.
///
/// ```dart
/// TonePill(label: 'يلزم اشتراك', tone: AppTone.danger, size: PillSize.small)
/// ```
class TonePill extends StatelessWidget {
  const TonePill({
    super.key,
    required this.label,
    required this.tone,
    this.size = PillSize.regular,
    this.icon,
  });

  final String label;
  final AppTone tone;
  final PillSize size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = tone.colors(context);
    final bool small = size == PillSize.small;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? AppSpacing.sm : AppSpacing.md - 4,
        vertical: small ? 2 : AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: small ? 12 : 14, color: colors.foreground),
            AppGaps.horizontalXs,
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall(
                color: colors.foreground,
                weight: AppFontWeights.semiBold,
                height: 1.3,
              ).copyWith(fontSize: small ? 11 : 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows ANY status enum (ViolationStage, TaskStatus, SyncStatus,
/// ViolationCategory, DueState...) with its own label and color.
///
/// ```dart
/// StatusPill(status: ViolationStageLabel(ViolationStage.returned)) // مُعادة
/// StatusPill(status: SyncStatus.rejected, detail: 'دخلت التصالح') // مرفوضة: …
/// StatusPill(status: TaskStatus.delivered, detail: 'أمس')        // تم التسليم · أمس
/// ```
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    this.detail,
    this.size = PillSize.regular,
  });

  final ToneLabel status;

  /// Extra text after the label: a reason or a date.
  final String? detail;
  final PillSize size;

  @override
  Widget build(BuildContext context) {
    final String label = status.label(context.tr);
    return TonePill(
      label: detail == null ? label : '$label · $detail',
      tone: status.tone,
      size: size,
    );
  }
}

/// The small round number next to a section title ("المسودات ②").
class CountBubble extends StatelessWidget {
  const CountBubble(this.count, {super.key, this.tone = AppTone.brand});

  final int count;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = tone.colors(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '$count',
        style: AppTextStyles.bodySmall(
          color: colors.foreground,
          weight: AppFontWeights.semiBold,
        ),
      ),
    );
  }
}
