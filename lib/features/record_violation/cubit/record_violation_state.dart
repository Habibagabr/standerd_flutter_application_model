import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/codings.dart';
import '../domain/entities/violation_draft.dart';
import '../domain/enums/field_error.dart';
import '../domain/enums/recording_step.dart';
import '../domain/enums/violation_field.dart';
import '../domain/rules/violation_field_rules.dart';

part 'record_violation_state.freezed.dart';

typedef FieldView = ({
  bool visible,
  bool required,
  Object? value,
  FieldError? error,
});

@freezed
sealed class RecordViolationState with _$RecordViolationState {
  const factory RecordViolationState.loading() = RecordViolationLoading;

  const factory RecordViolationState.editing({
    required ViolationDraft draft,
    required Codings codings,
    required RecordingStep step,
    @Default(<RecordingStep>{}) Set<RecordingStep> attemptedSteps,
    @Default(0) int validationRound,
  }) = RecordViolationEditing;

  const factory RecordViolationState.failure(String message) =
      RecordViolationFailure;
}

extension RecordViolationEditingView on RecordViolationEditing {
  FieldView viewOf(ViolationField field) => (
    visible: ViolationFieldRules.isVisible(field, draft),
    required: ViolationFieldRules.isRequired(field, draft),
    value: draft.valueOf(field),
    error: attemptedSteps.contains(field.step)
        ? ViolationFieldRules.validate(field, draft)
        : null,
  );
}
