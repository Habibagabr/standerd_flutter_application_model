import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../enums/recording_step.dart';

class RecordStepActions extends StatelessWidget {
  const RecordStepActions({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final RecordViolationCubit cubit = context.read<RecordViolationCubit>();
    final RecordingStep step = context.select(
      (RecordViolationCubit bloc) =>
          (bloc.state as RecordViolationEditing).step,
    );
    return BottomActionBar(
      primaryLabel: step.isLast ? tr.sendViolation : tr.next,
      onPrimary: step.isLast ? null : cubit.next,
      secondaryLabel: step.isFirst ? tr.cancel : tr.previous,
      onSecondary: step.isFirst
          ? () => Navigator.maybePop(context)
          : cubit.previous,
    );
  }
}
