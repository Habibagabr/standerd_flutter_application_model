import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/recording_step.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';
import 'package:standerd_flutter_application_model/features/record_violation/ui/layout/record_step_sections.dart';

void main() {
  test('every field step shows each of its fields once, in order', () {
    for (final RecordingStep step in RecordingStep.values) {
      if (step.layout != StepLayout.fields) continue;
      final List<ViolationField> shown = [
        for (final FieldSection section in RecordStepSections.of(step))
          ...section.fields,
      ];
      expect(shown, step.fields, reason: step.name);
    }
  });
}
