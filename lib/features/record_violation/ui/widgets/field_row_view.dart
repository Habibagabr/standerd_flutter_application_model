import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../enums/violation_field.dart';
import 'field_input.dart';

class FieldRowView extends StatelessWidget {
  const FieldRowView({super.key, required this.fields, required this.keys});

  final List<ViolationField> fields;
  final Map<ViolationField, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    if (fields case [final ViolationField field]) {
      return FieldInput(key: keys[field], field: field);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < fields.length; i++) ...[
          if (i > 0) AppGaps.horizontalSm,
          Expanded(
            child: FieldInput(key: keys[fields[i]], field: fields[i]),
          ),
        ],
      ],
    );
  }
}
