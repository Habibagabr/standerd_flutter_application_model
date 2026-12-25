import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../enums/recording_step.dart';
import 'step_fields_view.dart';

class RecordStepBody extends StatelessWidget {
  const RecordStepBody({super.key});

  @override
  Widget build(BuildContext context) {
    final RecordingStep step = context.select(
      (RecordViolationCubit cubit) =>
          (cubit.state as RecordViolationEditing).step,
    );
    return switch (step.layout) {
      StepLayout.fields => StepFieldsView(key: ValueKey(step), step: step),
      StepLayout.constructions ||
      StepLayout.media ||
      StepLayout.review => const SizedBox.shrink(),
    };
  }
}
