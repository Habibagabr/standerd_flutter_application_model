import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/record_violation_cubit.dart';
import '../enums/violation_field.dart';

class FieldDateInput extends StatelessWidget {
  const FieldDateInput({super.key, required this.field, required this.value});

  final ViolationField field;
  final DateTime? value;

  Future<void> _pick(BuildContext context) async {
    final RecordViolationCubit cubit = context.read<RecordViolationCubit>();
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked != null) cubit.updateField(field, picked);
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? date = value;
    return AppTextField(
      key: ValueKey(date),
      initialValue: date == null
          ? null
          : MaterialLocalizations.of(context).formatCompactDate(date),
      hint: field.placeholder(context.tr),
      readOnly: true,
      suffixIcon: const Icon(Icons.calendar_today_outlined),
      onTap: () => _pick(context),
    );
  }
}
