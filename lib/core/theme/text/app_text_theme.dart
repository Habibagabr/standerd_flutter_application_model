import 'package:flutter/material.dart';

import '../colors/app_theme_colors.dart';
import 'app_font_weights.dart';
import 'app_text_styles.dart';

TextTheme buildTextTheme(AppThemeColors c) {
  return TextTheme(
    headlineLarge: AppTextStyles.headlineLarge(color: c.textOnBackground),
    headlineMedium: AppTextStyles.headlineMedium(color: c.textOnBackground),
    headlineSmall: AppTextStyles.headlineSmall(color: c.textOnBackground),
    bodyLarge: AppTextStyles.bodyLarge(color: c.textOnBackground),
    bodyMedium: AppTextStyles.bodyMedium(color: c.textOnBackground),
    bodySmall: AppTextStyles.bodySmall(color: c.textSecondary),
    labelLarge: AppTextStyles.bodyMedium(
      color: c.textOnButton,
      weight: AppFontWeights.semiBold,
    ),
  );
}
