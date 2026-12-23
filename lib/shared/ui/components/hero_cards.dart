import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_avatar.dart';
import '../tokens/app_tone.dart';

/// The black card with the big amount ("2,747.26 ج.م") on the violation
/// value screen.
class ValueHeroCard extends StatelessWidget {
  const ValueHeroCard({
    super.key,
    required this.caption,
    required this.value,
    this.footnote,
  });

  /// "قيمة المخالفة 203425 · رش مياه".
  final String caption;

  /// Already formatted, e.g. `2747.26.toMoney(context)`.
  final String value;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final Color soft = AppPalette.white.withValues(alpha: 0.75);
    return Container(
      width: double.infinity,
      padding: padding(all: AppSpacing.md + 4),
      decoration: BoxDecoration(
        color: AppPalette.nearBlack,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: AppTextStyles.bodySmall(color: soft)),
          AppGaps.verticalSm,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: AppTextStyles.headlineLarge(color: AppPalette.white),
            ),
          ),
          if (footnote != null) ...[
            AppGaps.verticalSm,
            Text(footnote!, style: AppTextStyles.bodySmall(color: soft)),
          ],
        ],
      ),
    );
  }
}

/// The result of an action: a round check, a title, a line, and an
/// optional big number ("شُجّلت المخالفة · 203425", "تم التحصيل").
class ResultHeroCard extends StatelessWidget {
  const ResultHeroCard({
    super.key,
    required this.title,
    this.subtitle,
    this.highlight,
    this.tone = AppTone.success,
    this.icon = Icons.check_rounded,
  });

  final String title;
  final String? subtitle;

  /// The big red number under the subtitle.
  final String? highlight;
  final AppTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors toneColors = tone.colors(context);

    return Container(
      width: double.infinity,
      padding: padding(all: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.dividerColor),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: toneColors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: toneColors.foreground),
          ),
          AppGaps.verticalMd,
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall(color: colors.textOnCard),
          ),
          if (subtitle != null) ...[
            AppGaps.verticalXs,
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall(color: colors.textSecondary),
            ),
          ],
          if (highlight != null) ...[
            AppGaps.verticalSm,
            Text(
              highlight!,
              style: AppTextStyles.headlineLarge(
                color: AppTone.brand.solid(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The top of "حسابي": initials, name, a black role pill and the employee
/// number line.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.roleLabel,
    this.details,
  });

  final String name;
  final String roleLabel;

  /// "الرقم الوظيفي [0000] · [الوظيفة]".
  final String? details;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors brand = AppTone.brand.colors(context);
    final ToneColors dark = AppTone.dark.colors(context);

    return Container(
      width: double.infinity,
      padding: padding(all: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.dividerColor),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: brand.background,
              shape: BoxShape.circle,
            ),
            // The template's avatar already knows how to pick initials
            // (Arabic included): reuse it instead of writing it again.
            child: Text(
              AppAvatar.initialsOf(name),
              style: AppTextStyles.headlineMedium(color: brand.foreground),
            ),
          ),
          AppGaps.verticalMd,
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall(color: colors.textOnCard),
          ),
          AppGaps.verticalSm,
          Container(
            padding: padding(horizontal: AppSpacing.sm + 2, vertical: 2),
            decoration: BoxDecoration(
              color: dark.background,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              roleLabel,
              style: AppTextStyles.bodySmall(color: dark.foreground),
            ),
          ),
          if (details != null) ...[
            AppGaps.verticalSm,
            Text(
              details!,
              style: AppTextStyles.bodySmall(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
