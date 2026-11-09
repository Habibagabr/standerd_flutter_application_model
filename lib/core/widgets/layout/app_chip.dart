import 'package:flutter/material.dart';

/// A chip in the app's chip theme (colors, shape and text from AppTheme).
///
/// ```dart
/// AppChip(label: 'Shoes')                                  // a tag
/// AppChip(label: 'Open', selected: true, onSelected: ...)  // a filter
/// AppChip(label: 'Red', onDeleted: () => remove('Red'))    // removable
/// AppChip(label: 'Nearby', icon: Icons.place_outlined, onTap: ...)
/// ```
///
/// Filters in a row: put them in `Wrap(spacing: AppSpacing.sm, ...)`.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onTap,
    this.onDeleted,
  });

  final String label;
  final IconData? icon;

  /// With [onSelected], the chip is a filter that can be on or off.
  final bool selected;
  final ValueChanged<bool>? onSelected;

  /// A chip that does one thing when tapped (no on / off).
  final VoidCallback? onTap;

  /// Shows an × that calls this.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final Widget? avatar = icon == null ? null : Icon(icon, size: 18);
    final Text text = Text(label);

    if (onSelected != null) {
      final ChipThemeData theme = ChipTheme.of(context);
      return FilterChip(
        avatar: selected ? null : avatar,
        label: text,
        selected: selected,
        onSelected: onSelected,
        onDeleted: onDeleted,
        // Selected chips use the theme's "on selected" text color.
        labelStyle: selected ? theme.secondaryLabelStyle : null,
      );
    }
    if (onTap != null) {
      return ActionChip(avatar: avatar, label: text, onPressed: onTap);
    }
    return Chip(avatar: avatar, label: text, onDeleted: onDeleted);
  }
}
