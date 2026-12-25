import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../enums/recording_step.dart';

class RecordStepHeader extends StatelessWidget {
  const RecordStepHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final RecordingStep step = context.select(
      (RecordViolationCubit cubit) =>
          (cubit.state as RecordViolationEditing).step,
    );
    return WizardProgressHeader(
      current: step.number,
      total: RecordingStep.values.length,
      stepTitle: step.title(context.tr),
    );
  }
}
