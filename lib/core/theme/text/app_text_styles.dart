import 'package:flutter/material.dart';

import 'app_font_sizes.dart';
import 'app_font_weights.dart';

abstract final class AppTextStyles {
  /// Main screen titles.
  static TextStyle headlineLarge({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.headlineLarge,
    weight ?? AppFontWeights.bold,
    color,
    height,
  );

  /// Section headers.
  static TextStyle headlineMedium({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.headlineMedium,
    weight ?? AppFontWeights.semiBold,
    color,
    height,
  );

  /// Card titles.
  static TextStyle headlineSmall({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.headlineSmall,
    weight ?? AppFontWeights.semiBold,
    color,
    height,
  );

  static TextStyle bodyLarge({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.bodyLarge,
    weight ?? AppFontWeights.regular,
    color,
    height,
  );

  static TextStyle bodyMedium({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.bodyMedium,
    weight ?? AppFontWeights.regular,
    color,
    height,
  );

  /// Captions and hints.
  static TextStyle bodySmall({
    Color? color,
    FontWeight? weight,
    double? height,
  }) => _style(
    AppFontSizes.bodySmall,
    weight ?? AppFontWeights.regular,
    color,
    height,
  );

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color? color,
    double? height,
  ) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
