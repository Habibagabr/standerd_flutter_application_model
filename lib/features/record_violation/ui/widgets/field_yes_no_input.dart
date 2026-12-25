import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../enums/violation_field.dart';

class FieldYesNoInput extends StatelessWidget {
  const FieldYesNoInput({super.key, required this.field, required this.value});

  final ViolationField field;
  final bool? value;

  @override
  Widget build(BuildContext context) {
    final ({String yes, String no}) labels = field.yesNoLabels(context.tr);
    return ChoicePills<bool>(
      options: [AppOption(true, labels.yes), AppOption(false, labels.no)],
      selected: value,
      onChanged: (answer) =>
          context.read<RecordViolationCubit>().updateField(field, answer),
    );
  }
}
