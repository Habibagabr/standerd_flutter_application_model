import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';

/// The white "HTS" square with "HTS Group" under it, at the end of every
/// header.
class HtsLogoBox extends StatelessWidget {
  const HtsLogoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppPalette.white,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            'HTS',
            style: AppTextStyles.bodySmall(
              color: AppPalette.red,
              weight: AppFontWeights.bold,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'HTS Group',
          style: AppTextStyles.bodySmall(
            color: AppPalette.white,
          ).copyWith(fontSize: 9),
        ),
      ],
    );
  }
}

/// The red header of every screen: role tag, title, subtitle, the HTS logo,
/// and a back button on inner screens.
///
/// ```dart
/// AppScreenHeader(
///   roleTag: AppRole.registrar.screenTag(context.tr),
///   title: 'مخالفاتي',
///   subtitle: 'كل ما سجلته · التعدي والمخالفات',
///   onBack: () => context.pop(),   // null on a tab's main screen
/// )
/// ```
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.roleTag,
    this.onBack,
  });

  final String title;
  final String? subtitle;

  /// "شاشة مسجل المخالفات والخلسات"; hidden when null.
  final String? roleTag;

  /// Shows the back button.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final double statusBar = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: context.appColors.appBarColor,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        statusBar + AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + 4,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            _BackButton(onPressed: onBack!),
            AppGaps.horizontalMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (roleTag != null) ...[
                  _RoleTag(roleTag!),
                  AppGaps.verticalXs,
                ],
                Text(
                  title,
                  style: AppTextStyles.headlineSmall(color: AppPalette.white),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall(
                      color: AppPalette.white.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
          AppGaps.horizontalMd,
          const HtsLogoBox(),
        ],
      ),
    );
  }
}

class _RoleTag extends StatelessWidget {
  const _RoleTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: AppTextStyles.bodySmall(
          color: AppPalette.red,
          weight: AppFontWeights.bold,
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox.square(
          dimension: 44,
          // Points to the start side: right in Arabic, left in English.
          child: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_right_rounded
                : Icons.chevron_left_rounded,
            color: AppPalette.white,
            semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
          ),
        ),
      ),
    );
  }
}

/// The step bar of the 9-step recording wizard:
/// "الخطوة 2 من 9: الموقع ........ مسودة محفوظة على الجهاز" + segments.
class WizardProgressHeader extends StatelessWidget {
  const WizardProgressHeader({
    super.key,
    required this.current,
    required this.total,
    required this.stepTitle,
    this.showDraftSaved = true,
  }) : assert(current >= 1 && current <= total);

  /// 1-based.
  final int current;
  final int total;
  final String stepTitle;

  /// "مسودة محفوظة على الجهاز" at the end.
  final bool showDraftSaved;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;

    return Container(
      color: colors.cardColor,
      // padding() returns symmetric insets when `horizontal` is given, so
      // top / bottom would be ignored: use horizontal + vertical.
      padding: padding(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 4,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr.wizardStep(current, total, stepTitle),
                  style: AppTextStyles.bodyMedium(
                    color: colors.textOnCard,
                    weight: AppFontWeights.bold,
                  ),
                ),
              ),
              if (showDraftSaved)
                Text(
                  context.tr.draftSavedOnDevice,
                  style: AppTextStyles.bodySmall(color: colors.textSecondary),
                ),
            ],
          ),
          AppGaps.verticalSm,
          Row(
            children: [
              for (int i = 1; i <= total; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current
                          ? colors.buttonColor
                          : colors.buttonDisabledColor,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
                if (i < total) const SizedBox(width: 4),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
