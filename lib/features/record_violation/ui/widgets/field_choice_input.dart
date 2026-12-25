import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../../domain/entities/coding_option.dart';
import '../../domain/entities/codings.dart';
import '../enums/violation_field.dart';

class FieldChoiceInput extends StatelessWidget {
  const FieldChoiceInput({super.key, required this.field, required this.value});

  final ViolationField field;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final Codings codings = context.select(
      (RecordViolationCubit cubit) =>
          (cubit.state as RecordViolationEditing).codings,
    );
    return ChoicePills<String>(
      options: [
        for (final CodingOption option in codings.optionsFor(field))
          AppOption(option.code, option.label),
      ],
      selected: value,
      onChanged: (code) =>
          context.read<RecordViolationCubit>().updateField(field, code),
    );
  }
}
