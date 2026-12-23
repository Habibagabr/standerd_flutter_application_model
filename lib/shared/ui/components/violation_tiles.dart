import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';
import 'cards.dart';
import 'pills.dart';

/// One line in a violations list: "203431 · رش مياه" and its status pill,
/// with an optional second line.
///
/// ```dart
/// ViolationSummaryTile(
///   number: '203399', title: 'وصلة خلسة مياه',
///   subtitle: 'السبب: … · أمس 14:05',
///   status: ViolationStageLabel(ViolationStage.returned),
///   highlight: AppTone.danger,          // the red border of a returned one
/// )
/// ```
class ViolationSummaryTile extends StatelessWidget {
  const ViolationSummaryTile({
    super.key,
    required this.title,
    this.number,
    this.subtitle,
    this.status,
    this.statusDetail,
    this.highlight,
    this.onTap,
  });

  /// Shown bold before the title; null for drafts and sync operations.
  final String? number;
  final String title;
  final String? subtitle;
  final ToneLabel? status;

  /// Extra text in the pill: a reason or a date.
  final String? statusDetail;
  final AppTone? highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final TextStyle titleStyle = AppTextStyles.bodyMedium(
      color: colors.textOnCard,
      weight: AppFontWeights.semiBold,
    );

    return SectionCard(
      highlight: highlight,
      onTap: onTap,
      gap: AppSpacing.xs,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (number != null)
                      TextSpan(
                        text: '$number · ',
                        style: titleStyle.copyWith(
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                    TextSpan(text: title),
                  ],
                ),
                style: titleStyle,
              ),
            ),
            if (status != null) ...[
              AppGaps.horizontalSm,
              StatusPill(status: status!, detail: statusDetail),
            ],
          ],
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: AppTextStyles.bodySmall(color: colors.textSecondary),
          ),
      ],
    );
  }
}

/// The bigger card of the task lists (warnings, cut-off, removal, review):
///
/// ```text
/// مخالفة رقم 203412                 [متأخرة يومين]
/// [مخالفة] 2- شروط تعاقد من نشاط لنشاط · الإنذار الأول
/// [اسم المخالف رباعي]
/// المنطقة 12 · مربع 4 · شارع [اسم الشارع]
/// ```
class ViolationTaskCard extends StatelessWidget {
  const ViolationTaskCard({
    super.key,
    required this.title,
    this.category,
    this.description,
    this.emphasis,
    this.footer,
    this.status,
    this.onTap,
  });

  /// "مخالفة رقم 203412" or just "203424".
  final String title;

  /// A small tag before [description] ("تعدي" / "مخالفة").
  final ToneLabel? category;

  /// The type and stage line.
  final String? description;

  /// A bold line, usually the offender's name.
  final String? emphasis;

  /// The last grey line: the address, or "سجلها: … · أمس 16:40".
  final String? footer;
  final ToneLabel? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;

    return SectionCard(
      onTap: onTap,
      gap: AppSpacing.xs,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyLarge(
                  color: colors.textOnCard,
                  weight: AppFontWeights.bold,
                ),
              ),
            ),
            if (status != null) StatusPill(status: status!),
          ],
        ),
        if (description != null || category != null)
          Row(
            children: [
              if (category != null) ...[
                StatusPill(status: category!, size: PillSize.small),
                AppGaps.horizontalSm,
              ],
              if (description != null)
                Expanded(
                  child: Text(
                    description!,
                    style: AppTextStyles.bodyMedium(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        if (emphasis != null) ...[
          AppGaps.verticalXs,
          Text(
            emphasis!,
            style: AppTextStyles.bodyMedium(
              color: colors.textOnCard,
              weight: AppFontWeights.bold,
            ),
          ),
        ],
        if (footer != null)
          Text(
            footer!,
            style: AppTextStyles.bodySmall(color: colors.textSecondary),
          ),
      ],
    );
  }
}
