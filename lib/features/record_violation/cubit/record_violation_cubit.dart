import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../core/network/api/api_result.dart';
import '../../../shared/domain/enums/violation_category.dart';
import '../data/repository/codings_repository.dart';
import '../data/repository/drafts_repository.dart';
import '../data/repository/location_repository.dart';
import '../domain/entities/codings.dart';
import '../domain/entities/violation_draft.dart';
import '../domain/enums/recording_step.dart';
import '../domain/enums/violation_field.dart';
import '../domain/rules/violation_field_rules.dart';
import 'record_violation_state.dart';

class RecordViolationCubit extends Cubit<RecordViolationState>
    with BasicCubit<RecordViolationState> {
  RecordViolationCubit(
    this._draftsRepository,
    this._codingsRepository,
    this._locationRepository,
  ) : super(const RecordViolationState.loading());

  static const Duration saveDelay = Duration(milliseconds: 500);

  final DraftsRepository _draftsRepository;
  final CodingsRepository _codingsRepository;
  final LocationRepository _locationRepository;
  Timer? _saveTimer;
  String _branchId = '';
  Future<ApiResult<ViolationDraft>> Function()? _loadDraft;

  Future<void> startNew({
    required ViolationCategory category,
    required String branchId,
  }) {
    final ViolationDraft draft = _draftsRepository.createDraft(category);
    _branchId = branchId;
    _loadDraft = () async => ApiSuccess(draft);
    return retry();
  }

  Future<void> resume({required String draftId, required String branchId}) {
    _branchId = branchId;
    _loadDraft = () => _draftsRepository.getDraft(draftId);
    return retry();
  }

  Future<void> retry() async {
    final Future<ApiResult<ViolationDraft>> Function()? loadDraft = _loadDraft;
    if (loadDraft == null) return;
    emit(const RecordViolationState.loading());
    final (
      ApiResult<Codings> codingsResult,
      ApiResult<ViolationDraft> draftResult,
    ) = await (
      _codingsRepository.getCodings(
        branchId: _branchId,
        cancelToken: cancelToken,
      ),
      loadDraft(),
    ).wait;
    handle(
      codingsResult,
      onSuccess: (codings) => handle(
        draftResult,
        onSuccess: (draft) => _show(_editing(draft, codings)),
        onFailure: (failure) =>
            emit(RecordViolationState.failure(failure.message)),
      ),
      onFailure: (failure) =>
          emit(RecordViolationState.failure(failure.message)),
    );
  }

  void updateField(ViolationField field, Object? value) {
    if (state case final RecordViolationEditing s) {
      if (s.draft.valueOf(field) == value) return;
      final Map<ViolationField, Object?> values = {...s.draft.values};
      if (value == null) {
        values.remove(field);
      } else {
        values[field] = value;
      }
      _removeChildren(values, field);
      emit(
        s.copyWith(
          draft: s.draft.copyWith(values: values, updatedAt: DateTime.now()),
        ),
      );
      _saveTimer?.cancel();
      _saveTimer = Timer(saveDelay, () => unawaited(_saveNow()));
    }
  }

  Future<void> refreshLocation() async {
    handle(
      await _locationRepository.current(cancelToken: cancelToken),
      onSuccess: (point) => updateField(ViolationField.geoLocation, point),
      onFailure: (_) {},
    );
  }

  void next() {
    if (state case final RecordViolationEditing s when !s.step.isLast) {
      if (ViolationFieldRules.isStepValid(s.step, s.draft)) {
        _moveTo(s, RecordingStep.values[s.step.index + 1]);
      } else {
        emit(
          s.copyWith(
            attemptedSteps: {...s.attemptedSteps, s.step},
            validationRound: s.validationRound + 1,
          ),
        );
      }
    }
  }

  void previous() {
    if (state case final RecordViolationEditing s when !s.step.isFirst) {
      _moveTo(s, RecordingStep.values[s.step.index - 1]);
    }
  }

  void goToStep(RecordingStep step) {
    if (state case final RecordViolationEditing s when step != s.step) {
      final bool canReach =
          step.index < s.step.index ||
          ViolationFieldRules.firstInvalidStep(s.draft, before: step) == null;
      if (canReach) _moveTo(s, step);
    }
  }

  static RecordViolationEditing _editing(
    ViolationDraft draft,
    Codings codings,
  ) {
    final RecordingStep step =
        ViolationFieldRules.firstInvalidStep(
          draft,
          before: draft.currentStep,
        ) ??
        draft.currentStep;
    return RecordViolationEditing(
      draft: draft,
      codings: codings,
      step: step,
      attemptedSteps: step == draft.currentStep ? const {} : {step},
    );
  }

  static void _removeChildren(
    Map<ViolationField, Object?> values,
    ViolationField parent,
  ) {
    for (final ViolationField child in ViolationField.values) {
      if (child.parent == parent) {
        values.remove(child);
        _removeChildren(values, child);
      }
    }
  }

  void _moveTo(RecordViolationEditing s, RecordingStep step) {
    final RecordingStep furthest = step.index > s.draft.currentStep.index
        ? step
        : s.draft.currentStep;
    _show(
      s.copyWith(step: step, draft: s.draft.copyWith(currentStep: furthest)),
    );
    unawaited(_saveNow());
  }

  void _show(RecordViolationEditing s) {
    emit(s);
    final bool needsLocation =
        s.step == RecordingStep.location &&
        s.draft.valueOf(ViolationField.geoLocation) == null;
    if (needsLocation) unawaited(refreshLocation());
  }

  Future<void> _saveNow() async {
    _saveTimer?.cancel();
    if (state case final RecordViolationEditing s) {
      await _draftsRepository.saveDraft(s.draft);
    }
  }

  @override
  Future<void> close() async {
    if (_saveTimer?.isActive ?? false) await _saveNow();
    return super.close();
  }
}
