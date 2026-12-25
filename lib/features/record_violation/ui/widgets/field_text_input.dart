import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../domain/enums/field_kind.dart';
import '../enums/violation_field.dart';

class FieldTextInput extends StatelessWidget {
  const FieldTextInput({super.key, required this.field, required this.value});

  final ViolationField field;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final bool digitsOnly = switch (field.kind) {
      FieldKind.number || FieldKind.phone || FieldKind.subscription => true,
      _ => false,
    };
    return AppTextField(
      initialValue: value,
      hint: field.placeholder(context.tr),
      keyboardType: switch (field.kind) {
        FieldKind.phone => TextInputType.phone,
        FieldKind.number || FieldKind.subscription => TextInputType.number,
        FieldKind.longText => TextInputType.multiline,
        _ => TextInputType.text,
      },
      maxLines: field.kind == FieldKind.longText ? 4 : 1,
      maxLength: switch (field) {
        ViolationField.nationalId => 14,
        ViolationField.phone => 11,
        _ => null,
      },
      inputFormatters: digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      onChanged: (text) => context.read<RecordViolationCubit>().updateField(
        field,
        text.trim().isEmpty ? null : text,
      ),
    );
  }
}
