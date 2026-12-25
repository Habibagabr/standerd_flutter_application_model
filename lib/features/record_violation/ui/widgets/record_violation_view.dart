import 'package:flutter/material.dart';

import '../../../../shared/ui/app_ui.dart';
import 'record_step_actions.dart';
import 'record_step_body.dart';
import 'record_step_header.dart';

class RecordViolationView extends StatelessWidget {
  const RecordViolationView({super.key, required this.header});

  final Widget header;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: header,
      stepper: const RecordStepHeader(),
      body: const RecordStepBody(),
      bottomActions: const RecordStepActions(),
    );
  }
}
