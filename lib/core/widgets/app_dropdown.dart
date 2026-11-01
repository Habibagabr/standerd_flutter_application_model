import 'package:flutter/material.dart';

class AppDropdownItem<T> {
  const AppDropdownItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.prefixIcon,
    this.searchable = true,
    this.enabled = true,
    this.menuHeight = 300,
  });

  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;

  /// The selected value, or null for none.
  final T? value;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final bool searchable;
  final bool enabled;

  /// Max height of the open list; longer lists scroll.
  final double menuHeight;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      // Rebuilds the field when the selection changes from outside.
      key: ValueKey<T?>(value),
      initialSelection: value,
      onSelected: onChanged,
      enabled: enabled,
      expandedInsets: EdgeInsets.zero,
      menuHeight: menuHeight,
      label: label == null ? null : Text(label!),
      hintText: hint,
      leadingIcon: prefixIcon == null ? null : Icon(prefixIcon),
      enableFilter: searchable,
      enableSearch: searchable,
      requestFocusOnTap: searchable,
      dropdownMenuEntries: [
        for (final item in items)
          DropdownMenuEntry<T>(
            value: item.value,
            label: item.label,
            leadingIcon: item.icon == null ? null : Icon(item.icon),
          ),
      ],
    );
  }
}
