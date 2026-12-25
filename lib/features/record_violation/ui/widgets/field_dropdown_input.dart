import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../../domain/entities/coding_option.dart';
import '../../domain/entities/codings.dart';
import '../enums/violation_field.dart';

class FieldDropdownInput extends StatelessWidget {
  const FieldDropdownInput({
    super.key,
    required this.field,
    required this.value,
  });

  final ViolationField field;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final ViolationField? parent = field.parent;
    final (Codings codings, Object? parentValue) = context.select(
      (RecordViolationCubit cubit) {
        final RecordViolationEditing state =
            cubit.state as RecordViolationEditing;
        return (
          state.codings,
          parent == null ? null : state.draft.valueOf(parent),
        );
      },
    );
    final List<CodingOption> options = codings.optionsFor(
      field,
      parentCode: parentValue as String?,
    );
    return AppDropdown<String>(
      items: [
        for (final CodingOption option in options)
          AppDropdownItem(value: option.code, label: option.label),
      ],
      value: value,
      hint: field.placeholder(context.tr),
      enabled: parent == null || parentValue != null,
      onChanged: (code) =>
          context.read<RecordViolationCubit>().updateField(field, code),
    );
  }
}
