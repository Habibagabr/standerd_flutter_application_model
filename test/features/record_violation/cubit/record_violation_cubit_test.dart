import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/core/network/api/api_result.dart';
import 'package:standerd_flutter_application_model/features/record_violation/cubit/record_violation_cubit.dart';
import 'package:standerd_flutter_application_model/features/record_violation/cubit/record_violation_state.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/repository/codings_repository.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/repository/drafts_repository.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/repository/location_repository.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/sources/codings_local_source.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/sources/codings_remote_source.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/codings.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/field_error.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/recording_step.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';
import 'package:standerd_flutter_application_model/shared/domain/enums/violation_category.dart';
import 'package:standerd_flutter_application_model/shared/domain/enums/violation_type.dart';

class FakeRemoteSource implements CodingsRemoteSource {
  FakeRemoteSource({this.online = true});

  final bool online;

  @override
  Future<ApiResult<Codings>> fetch({
    required String branchId,
    required CancelToken cancelToken,
  }) async => online
      ? const ApiSuccess(Codings.dummy)
      : const ApiFailure(
          AppFailure(type: ApiErrorType.noInternet, message: 'offline'),
        );
}

class FakeLocalSource implements CodingsLocalSource {
  @override
  Codings? read(String branchId) => null;

  @override
  Future<void> write(String branchId, Codings codings) async {}
}

void main() {
  const String branchId = 'B-SOHAG';
  late DraftsRepository drafts;
  late RecordViolationCubit cubit;

  RecordViolationCubit build({bool online = true}) => RecordViolationCubit(
    drafts,
    CodingsRepository(
      remote: FakeRemoteSource(online: online),
      local: FakeLocalSource(),
    ),
    LocationRepository(),
  );

  RecordViolationEditing editing() => cubit.state as RecordViolationEditing;

  setUp(() {
    drafts = DraftsRepository();
    cubit = build();
  });

  tearDown(() => cubit.close());

  group('opening', () {
    test('a new draft starts empty on the first step', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      expect(editing().step, RecordingStep.type);
      expect(editing().draft.values, isEmpty);
    });

    test('a valid draft opens where the user stopped', () async {
      await cubit.resume(draftId: '9', branchId: branchId);
      expect(editing().step, RecordingStep.building);
      expect(editing().attemptedSteps, isEmpty);
    });

    test('a draft with a broken earlier step opens on that step', () async {
      await cubit.resume(draftId: '27', branchId: branchId);
      expect(editing().step, RecordingStep.media);
      expect(editing().attemptedSteps, {RecordingStep.media});
    });

    test('an unknown draft fails', () async {
      await cubit.resume(draftId: 'nope', branchId: branchId);
      expect(cubit.state, isA<RecordViolationFailure>());
    });

    test('first launch without internet fails', () async {
      await cubit.close();
      cubit = build(online: false);
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      expect(cubit.state, isA<RecordViolationFailure>());
    });
  });

  group('updateField', () {
    test('changing the group clears the area and everything under it', () async {
      await cubit.resume(draftId: '27', branchId: branchId);
      cubit.updateField(ViolationField.group, 'G-1');
      final Map<ViolationField, Object?> values = editing().draft.values;
      expect(values[ViolationField.group], 'G-1');
      for (final ViolationField child in [
        ViolationField.area,
        ViolationField.residentialBlock,
        ViolationField.street,
        ViolationField.building,
      ]) {
        expect(values.containsKey(child), isFalse, reason: child.name);
      }
      expect(values[ViolationField.offenderName], isNotNull);
    });

    test('choosing the same value again changes nothing', () async {
      await cubit.resume(draftId: '27', branchId: branchId);
      final RecordViolationState before = cubit.state;
      cubit.updateField(ViolationField.group, 'G-3');
      expect(identical(cubit.state, before), isTrue);
    });

    test('changing the type keeps the hidden values', () async {
      await cubit.resume(draftId: '28', branchId: branchId);
      cubit.updateField(ViolationField.violationType, ViolationType.extraFloor);
      expect(editing().draft.valueOf(ViolationField.toDiameter), 'D-1');
    });
  });

  group('moving between steps', () {
    test('next on an invalid step stays and counts the attempt', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      cubit
        ..next()
        ..next();
      expect(editing().step, RecordingStep.type);
      expect(editing().attemptedSteps, {RecordingStep.type});
      expect(editing().validationRound, 2);
    });

    test('next on a valid step moves on and remembers the step', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      cubit
        ..updateField(ViolationField.violationType, ViolationType.waterStealth)
        ..next();
      expect(editing().step, RecordingStep.location);
      expect(editing().draft.currentStep, RecordingStep.location);
    });

    test('going back keeps the furthest step for the draft', () async {
      await cubit.resume(draftId: '9', branchId: branchId);
      cubit
        ..previous()
        ..previous();
      expect(editing().step, RecordingStep.location);
      expect(editing().draft.currentStep, RecordingStep.building);
    });

    test('opening the location step fills the location', () async {
      await cubit.resume(draftId: '10', branchId: branchId);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(editing().draft.valueOf(ViolationField.geoLocation), isNotNull);
    });

    test('previous goes back without checking', () async {
      await cubit.resume(draftId: '10', branchId: branchId);
      cubit.previous();
      expect(editing().step, RecordingStep.type);
    });

    test('goToStep cannot jump over an invalid step', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      cubit.goToStep(RecordingStep.review);
      expect(editing().step, RecordingStep.type);
    });
  });

  group('field view', () {
    test('errors show only after the user tried the step', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      expect(editing().viewOf(ViolationField.violationType).error, isNull);
      cubit.next();
      expect(
        editing().viewOf(ViolationField.violationType).error,
        FieldError.required,
      );
    });
  });

  group('saving', () {
    test('a change is saved after the user stops editing', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      final String id = editing().draft.id;
      cubit.updateField(ViolationField.offenderName, 'محمد أحمد علي حسن');
      expect((await drafts.getDraft(id)).dataOrNull, isNull);
      await Future<void>.delayed(
        RecordViolationCubit.saveDelay + const Duration(milliseconds: 100),
      );
      expect(
        (await drafts.getDraft(id)).dataOrNull?.valueOf(
          ViolationField.offenderName,
        ),
        'محمد أحمد علي حسن',
      );
    });

    test('closing the screen saves a pending change', () async {
      await cubit.startNew(
        category: ViolationCategory.encroachment,
        branchId: branchId,
      );
      final String id = editing().draft.id;
      cubit.updateField(ViolationField.offenderName, 'محمد أحمد علي حسن');
      await cubit.close();
      expect((await drafts.getDraft(id)).dataOrNull, isNotNull);
    });
  });
}
