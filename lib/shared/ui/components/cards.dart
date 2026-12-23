import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';
import 'pills.dart';

/// The white rounded box that groups content: "حالة الجهاز", "بيانات العمل",
/// "الوصلة والعداد", "سطر 1"...
///
/// ```dart
/// SectionCard(
///   title: 'سطر 1',
///   trailing: AppButton(label: 'حذف', variant: AppButtonVariant.subtle, ...),
///   children: [ ... ],
/// )
/// ```
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.children,
    this.gap = AppSpacing.sm,
    this.highlight,
    this.onTap,
  });

  final String? title;

  /// At the end of the title row: a tag, a count, a small button.
  final Widget? trailing;
  final List<Widget> children;

  /// Space between [children].
  final double gap;

  /// Colors the border, e.g. a returned item in danger.
  final AppTone? highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors? tone = highlight?.colors(context);

    return Material(
      color: colors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: tone?.border ?? colors.dividerColor,
          width: tone == null ? AppSizes.borderThin : AppSizes.borderThick,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding(all: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null || trailing != null) ...[
                Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: AppTextStyles.bodyLarge(
                            color: colors.textOnCard,
                            weight: AppFontWeights.bold,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    ?trailing,
                  ],
                ),
                SizedBox(height: gap),
              ],
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "label ........ value" on one line: "الاتصال ... متصل",
/// "رقم الإيصال ... RC-2026-004812".
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueTone,
    this.boldValue = true,
    this.divider = false,
  });

  final String label;
  final String value;

  /// Colors the value (e.g. the amount in brand red).
  final AppTone? valueTone;
  final bool boldValue;

  /// A thin line under the row (the breakdown of the violation value).
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTextStyles.bodyMedium(color: colors.textSecondary),
          ),
        ),
        AppGaps.horizontalSm,
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodyMedium(
              color: valueTone?.solid(context) ?? colors.textOnCard,
              weight: boldValue
                  ? AppFontWeights.semiBold
                  : AppFontWeights.regular,
            ),
          ),
        ),
      ],
    );
    if (!divider) return row;
    return Column(
      children: [
        Padding(padding: padding(vertical: AppSpacing.xs), child: row),
        Divider(height: 1, color: colors.dividerColor),
      ],
    );
  }
}

/// A list section title with an optional count: "المسودات ②".
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.count, this.trailing});

  final String title;
  final int? count;

  /// At the end, e.g. "عرض الكل".
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: AppTextStyles.bodyLarge(
              color: context.appColors.textOnBackground,
              weight: AppFontWeights.bold,
            ),
          ),
        ),
        if (count != null) ...[AppGaps.horizontalSm, CountBubble(count!)],
        if (trailing != null) ...[const Spacer(), trailing!],
      ],
    );
  }
}

/// A colored note box: info (blue), warning (amber), danger (pink), success
/// (green). With [title] and [icon] it is the bigger alert (e.g. "لا يوجد
/// اتصال بالإنترنت").
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.message,
    this.tone = AppTone.info,
    this.title,
    this.icon,
  });

  final String message;
  final AppTone tone;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = tone.colors(context);
    final bool bordered = title != null;

    return Container(
      width: double.infinity,
      padding: padding(all: AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.card,
        border: bordered ? Border.all(color: colors.border) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: colors.foreground),
            AppGaps.horizontalSm,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: AppTextStyles.bodyLarge(
                      color: colors.foreground,
                      weight: AppFontWeights.bold,
                    ),
                  ),
                Text(
                  message,
                  style: AppTextStyles.bodyMedium(
                    color: colors.foreground,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One KPI: a big number colored by its tone and a label under it.
@immutable
class KpiData {
  const KpiData({
    required this.value,
    required this.label,
    this.tone = AppTone.dark,
  });

  final String value;
  final String label;
  final AppTone tone;
}

class KpiCard extends StatelessWidget {
  const KpiCard({super.key, required this.data, this.onTap});

  final KpiData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return Material(
      color: colors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: colors.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
          child: Column(
            children: [
              FittedBox(
                child: Text(
                  data.value,
                  style: AppTextStyles.headlineMedium(
                    color: data.tone.solid(context),
                    weight: AppFontWeights.bold,
                  ),
                ),
              ),
              AppGaps.verticalXs,
              Text(
                data.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTextStyles.bodySmall(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 3 or 4 KPI boxes side by side, same height.
///
/// ```dart
/// KpiRow(items: const [
///   KpiData(value: '2', label: 'مسودات'),
///   KpiData(value: '14', label: 'مخالفات', tone: AppTone.info),
///   KpiData(value: '5', label: 'خلسات', tone: AppTone.brand),
///   KpiData(value: '3', label: 'لم تزامن', tone: AppTone.danger),
/// ])
/// ```
class KpiRow extends StatelessWidget {
  const KpiRow({super.key, required this.items, this.onTap});

  final List<KpiData> items;

  /// Called with the tapped KPI's index (e.g. to filter the list).
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight: every box as tall as the tallest one (a label on
    // two lines does not leave its neighbours shorter).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) AppGaps.horizontalSm,
            Expanded(
              child: KpiCard(
                data: items[i],
                onTap: onTap == null ? null : () => onTap!(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
