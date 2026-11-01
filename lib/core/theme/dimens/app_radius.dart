import 'package:flutter/material.dart';

/// Corner radii. Use the [BorderRadius] getters in decorations and shapes.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  /// Buttons, fields, chips, menus.
  static final BorderRadius control = BorderRadius.circular(md);

  /// Cards, dialogs, pickers.
  static final BorderRadius card = BorderRadius.circular(lg);

  /// Search bars.
  static final BorderRadius search = BorderRadius.circular(xl);
}
