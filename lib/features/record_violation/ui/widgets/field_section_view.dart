import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../../domain/rules/violation_field_rules.dart';
import '../enums/violation_field.dart';
import '../layout/record_step_sections.dart';
import 'field_row_view.dart';

class FieldSectionView extends StatelessWidget {
  const FieldSectionView({
    super.key,
    required this.section,
    required this.keys,
  });

  final FieldSection section;
  final Map<ViolationField, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    final (bool visible, ViolationCategory category) = context.select(
      (RecordViolationCubit bloc) {
        final RecordViolationEditing state =
            bloc.state as RecordViolationEditing;
        return (
          section.fields.any(
            (field) => ViolationFieldRules.isVisible(field, state.draft),
          ),
          state.draft.category,
        );
      },
    );
    if (!visible) return const SizedBox.shrink();

    final List<Widget> rows = [
      for (final List<ViolationField> row in section.rows)
        FieldRowView(fields: row, keys: keys),
    ];
    if (!section.card) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      );
    }

    final tr = context.tr;
    return Padding(
      padding: padding(bottom: AppSpacing.md),
      child: SectionCard(
        title: section.title?.call(tr, category),
        children: rows,
      ),
    );
  }
}
