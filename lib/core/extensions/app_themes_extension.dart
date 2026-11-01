import 'package:flutter/material.dart';

import '../theme/colors/app_theme_colors.dart';

extension AppThemeColorsContext on BuildContext {
  AppThemeColors get appColors => Theme.of(this).extension<AppThemeColors>()!;
}

extension AppTextThemeContext on BuildContext {
  TextTheme get textStyles => Theme.of(this).textTheme;
}
