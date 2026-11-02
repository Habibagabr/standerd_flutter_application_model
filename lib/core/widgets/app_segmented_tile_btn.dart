import 'package:flutter/material.dart';

class AppSegmentedTileBtn extends StatelessWidget {
  const AppSegmentedTileBtn({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.selected,
  });

  final Widget title;
  final String selected;
  final List<ButtonSegment<String>> value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: title,
      trailing: SegmentedButton<String>(
        segments: value,
        selected: {selected},
        onSelectionChanged: (codes) => onChanged(codes.first),
      ),
    );
  }
}
