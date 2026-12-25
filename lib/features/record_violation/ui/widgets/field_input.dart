import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/enums/field_kind.dart';
import '../enums/field_error.dart';
import '../enums/violation_field.dart';
import 'field_choice_input.dart';
import 'field_date_input.dart';
import 'field_dropdown_input.dart';
import 'field_geo_input.dart';
import 'field_text_input.dart';
import 'field_yes_no_input.dart';
import 'violation_type_input.dart';

class FieldInput extends StatelessWidget {
  const FieldInput({super.key, required this.field});

  final ViolationField field;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final ViolationCategory category =
        (context.read<RecordViolationCubit>().state as RecordViolationEditing)
            .draft
            .category;
    final String label =
        field == ViolationField.violationType &&
            category == ViolationCategory.encroachment
        ? tr.fieldViolationTypeEncroachment
        : field.label(tr);
    return BlocSelector<RecordViolationCubit, RecordViolationState, FieldView?>(
      selector: (state) =>
          state is RecordViolationEditing ? state.viewOf(field) : null,
      builder: (context, view) {
        if (view == null || !view.visible) return const SizedBox.shrink();
        return Padding(
          padding: padding(bottom: AppSpacing.md),
          child: LabeledField(
            label: label,
            isRequired: view.required,
            helper: field.hint(tr),
            errorText: view.error?.message(tr),
            child: switch (field.kind) {
              FieldKind.text ||
              FieldKind.longText ||
              FieldKind.number ||
              FieldKind.phone ||
              FieldKind.subscription => FieldTextInput(
                field: field,
                value: view.value as String?,
              ),
              FieldKind.dropdown => FieldDropdownInput(
                field: field,
                value: view.value as String?,
              ),
              FieldKind.choice when field == ViolationField.violationType =>
                ViolationTypeInput(value: view.value as ViolationType?),
              FieldKind.choice => FieldChoiceInput(
                field: field,
                value: view.value as String?,
              ),
              FieldKind.yesNo => FieldYesNoInput(
                field: field,
                value: view.value as bool?,
              ),
              FieldKind.date => FieldDateInput(
                field: field,
                value: view.value as DateTime?,
              ),
              FieldKind.geoLocation => FieldGeoInput(
                value: view.value as GeoPoint?,
              ),
              FieldKind.custom => const SizedBox.shrink(),
            },
          ),
        );
      },
    );
  }
}
