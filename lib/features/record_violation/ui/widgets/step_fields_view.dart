import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/theme.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../../domain/rules/violation_field_rules.dart';
import '../enums/recording_step.dart';
import '../enums/violation_field.dart';
import '../layout/record_step_sections.dart';
import 'field_section_view.dart';

class StepFieldsView extends StatefulWidget {
  const StepFieldsView({super.key, required this.step});

  final RecordingStep step;

  @override
  State<StepFieldsView> createState() => _StepFieldsViewState();
}

class _StepFieldsViewState extends State<StepFieldsView> {
  late final Map<ViolationField, GlobalKey> _keys = {
    for (final ViolationField field in widget.step.fields) field: GlobalKey(),
  };

  void _scrollToFirstError(BuildContext context, RecordViolationState state) {
    if (state is! RecordViolationEditing) return;
    final ViolationField? first = ViolationFieldRules.firstInvalid(
      state.step,
      state.draft,
    );
    final BuildContext? target = _keys[first]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 300),
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RecordViolationCubit, RecordViolationState>(
      listenWhen: (previous, current) =>
          previous is RecordViolationEditing &&
          current is RecordViolationEditing &&
          current.validationRound != previous.validationRound,
      listener: _scrollToFirstError,
      child: ListView(
        padding: padding(all: AppSpacing.md),
        children: [
          for (final FieldSection section in RecordStepSections.of(widget.step))
            FieldSectionView(section: section, keys: _keys),
        ],
      ),
    );
  }
}
