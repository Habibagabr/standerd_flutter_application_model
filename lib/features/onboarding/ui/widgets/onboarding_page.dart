import 'package:flutter/material.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../data/models/onboarding_page_model.dart';

/// One onboarding page: a big icon in a soft circle, a title and a line of text.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.page});

  final OnboardingPageModel page;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;

    return Padding(
      padding: padding(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: padding(all: AppSpacing.xl),
            decoration: BoxDecoration(
              color: colors.buttonColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, size: 96, color: colors.buttonColor),
          ),
          AppGaps.verticalXxl,
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: context.textStyles.headlineMedium,
          ),
          AppGaps.verticalMd,
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
