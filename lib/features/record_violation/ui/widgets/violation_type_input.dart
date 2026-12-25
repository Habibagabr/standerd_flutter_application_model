import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../enums/violation_field.dart';

class ViolationTypeInput extends StatelessWidget {
  const ViolationTypeInput({super.key, required this.value});

  final ViolationType? value;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final RecordViolationCubit cubit = context.read<RecordViolationCubit>();
    final (ViolationCategory category, Object? subService) = context.select(
      (RecordViolationCubit bloc) {
        final RecordViolationEditing state =
            bloc.state as RecordViolationEditing;
        return (
          state.draft.category,
          state.draft.valueOf(ViolationField.subService),
        );
      },
    );
    final List<ViolationType> types = ViolationType.optionsFor(
      category,
      subService,
    );
    return Column(
      children: [
        for (final ViolationType type in types)
          Padding(
            padding: padding(bottom: AppSpacing.sm),
            child: NumberedOptionTile(
              number: '${type.code}',
              title: type.label(tr),
              subtitle: type.description(tr),
              trailing: category == ViolationCategory.encroachment
                  ? OptionTrailing.radio
                  : OptionTrailing.none,
              selected: type == value,
              onTap: () =>
                  cubit.updateField(ViolationField.violationType, type),
            ),
          ),
      ],
    );
  }
}
