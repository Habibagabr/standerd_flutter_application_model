import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';

IconData _forwardChevron(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.chevron_left_rounded
    : Icons.chevron_right_rounded;

/// The big tiles on the registrar's home: "تعدي" (red) and "مخالفة شروط
/// تعاقد" (black).
///
/// ```dart
/// HomeActionCard(
///   icon: Icons.water_drop_outlined,
///   title: 'تعدي',
///   subtitle: 'خلسة مياه أو خلسة صرف صحي',
///   tone: AppTone.brand,
///   onTap: ...,
/// )
/// ```
class HomeActionCard extends StatelessWidget {
  const HomeActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tone = AppTone.brand,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// [AppTone.brand] (red) or [AppTone.dark] (black).
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final Color background = tone == AppTone.dark
        ? AppPalette.nearBlack
        : AppPalette.red;

    return Material(
      color: background,
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: Padding(
            padding: padding(
              horizontal: AppSpacing.md + 4,
              vertical: AppSpacing.lg,
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(
                    icon,
                    color: AppPalette.white,
                    size: AppSizes.iconLg,
                  ),
                ),
                AppGaps.horizontalMd,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.headlineSmall(
                          color: AppPalette.white,
                          weight: AppFontWeights.bold,
                        ),
                      ),
                      AppGaps.verticalXs,
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyMedium(
                          color: AppPalette.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(_forwardChevron(context), color: AppPalette.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How strong a [DecisionOptionCard] looks.
enum DecisionEmphasis { filled, outlined, plain }

/// One answer to "ماذا يريد المخالف أن يفعل؟": the recommended one filled
/// red, the others outlined or plain.
class DecisionOptionCard extends StatelessWidget {
  const DecisionOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.emphasis = DecisionEmphasis.outlined,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final DecisionEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final bool filled = emphasis == DecisionEmphasis.filled;
    final Color text = filled ? AppPalette.white : colors.textOnCard;

    return Material(
      color: filled ? colors.buttonColor : colors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: switch (emphasis) {
          DecisionEmphasis.filled => BorderSide.none,
          DecisionEmphasis.outlined => BorderSide(
            color: colors.textOnCard,
            width: AppSizes.borderThick,
          ),
          DecisionEmphasis.plain => BorderSide(color: colors.dividerColor),
        },
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding(all: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyLarge(
                  color: text,
                  weight: AppFontWeights.bold,
                ),
              ),
              AppGaps.verticalXs,
              Text(
                subtitle,
                style: AppTextStyles.bodySmall(
                  color: filled
                      ? AppPalette.white.withValues(alpha: 0.85)
                      : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the end of a [NumberedOptionTile] shows.
enum OptionTrailing {
  /// Nothing.
  none,

  /// A chevron: the tile opens something (users guide).
  chevron,

  /// A radio circle: one of several choices (نوع الخلسة).
  radio,
}

/// A tile with a number on the start side: the users guide, the choice of
/// stealth type, the list of violation types.
///
/// ```dart
/// NumberedOptionTile(
///   number: '2', title: 'شروط تعاقد من نشاط لنشاط',
///   tag: TonePill(label: 'يلزم اشتراك', tone: AppTone.danger, size: PillSize.small),
///   selected: true,
///   onTap: ...,
/// )
/// ```
class NumberedOptionTile extends StatelessWidget {
  const NumberedOptionTile({
    super.key,
    required this.number,
    required this.title,
    this.subtitle,
    this.tag,
    this.selected = false,
    this.trailing = OptionTrailing.none,
    this.circledNumber = false,
    this.onTap,
  });

  final String number;
  final String title;
  final String? subtitle;

  /// A small pill at the end ("يلزم اشتراك").
  final Widget? tag;

  /// Red border and soft red fill.
  final bool selected;
  final OptionTrailing trailing;

  /// The number in a soft red circle (users guide) instead of plain text.
  final bool circledNumber;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors brand = AppTone.brand.colors(context);

    return Material(
      color: selected ? brand.background : colors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: selected ? brand.foreground : colors.dividerColor,
          width: selected ? AppSizes.borderThick : AppSizes.borderThin,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding(all: AppSpacing.md),
          child: Row(
            children: [
              _Number(number, circled: circledNumber, color: brand),
              AppGaps.horizontalMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyMedium(
                        color: colors.textOnCard,
                        weight: AppFontWeights.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTextStyles.bodySmall(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (tag != null) ...[AppGaps.horizontalSm, tag!],
              ...switch (trailing) {
                OptionTrailing.none => const <Widget>[],
                OptionTrailing.chevron => [
                  AppGaps.horizontalSm,
                  Icon(_forwardChevron(context), color: colors.textSecondary),
                ],
                OptionTrailing.radio => [
                  AppGaps.horizontalSm,
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? brand.foreground : colors.borderColor,
                  ),
                ],
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.text, {required this.circled, required this.color});

  final String text;
  final bool circled;
  final ToneColors color;

  @override
  Widget build(BuildContext context) {
    final Text label = Text(
      text,
      style: AppTextStyles.bodyLarge(
        color: color.foreground,
        weight: AppFontWeights.bold,
      ),
    );
    if (!circled) return SizedBox(width: 28, child: Center(child: label));
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.background,
        shape: BoxShape.circle,
      ),
      child: label,
    );
  }
}
