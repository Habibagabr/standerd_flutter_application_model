import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/violation_draft.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/field_error.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/recording_step.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/rules/violation_field_rules.dart';
import 'package:standerd_flutter_application_model/shared/domain/enums/violation_category.dart';
import 'package:standerd_flutter_application_model/shared/domain/enums/violation_type.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 24);

  ViolationDraft draft(
    Map<ViolationField, Object?> values, {
    ViolationCategory category = ViolationCategory.contractViolation,
  }) => ViolationDraft(
    id: 'test',
    category: category,
    values: values,
    updatedAt: now,
  );

  group('violation type', () {
    test('codes are unique and match the server numbers', () {
      expect(ViolationType.values.map((type) => type.code).toSet().length, 12);
      expect(ViolationType.fromCode(8), ViolationType.waterSpraying);
      expect(ViolationType.fromCode(99), isNull);
      expect(ViolationType.fromCode(null), isNull);
    });

    test('encroachment has only the two stealth types', () {
      expect(
        ViolationType.values.where(
          (type) => type.category == ViolationCategory.encroachment,
        ),
        [ViolationType.waterStealth, ViolationType.sewageStealth],
      );
    });
  });

  group('visibility', () {
    test('toActivity shows for activity change only', () {
      expect(
        ViolationFieldRules.isVisible(
          ViolationField.toActivity,
          draft({ViolationField.violationType: ViolationType.activityChange}),
        ),
        isTrue,
      );
      expect(
        ViolationFieldRules.isVisible(
          ViolationField.toActivity,
          draft({ViolationField.violationType: ViolationType.meterTampering}),
        ),
        isFalse,
      );
    });

    test('subService is hidden for encroachment', () {
      expect(
        ViolationFieldRules.isVisible(
          ViolationField.subService,
          draft({}, category: ViolationCategory.encroachment),
        ),
        isFalse,
      );
    });

    test('noCutReason shows only when not cut', () {
      expect(
        ViolationFieldRules.isVisible(
          ViolationField.noCutReason,
          draft({ViolationField.isCut: false}),
        ),
        isTrue,
      );
      expect(
        ViolationFieldRules.isVisible(
          ViolationField.noCutReason,
          draft({ViolationField.isCut: true}),
        ),
        isFalse,
      );
    });
  });

  group('required', () {
    test('subscription is required for types 2, 3, 4, 6, 7, 12', () {
      for (final ViolationType type in [
        ViolationType.activityChange,
        ViolationType.meterTampering,
        ViolationType.meterRemoval,
        ViolationType.neighborHouse,
        ViolationType.extraFloor,
        ViolationType.meterRelocation,
      ]) {
        expect(
          ViolationFieldRules.isRequired(
            ViolationField.subscriptionNumber,
            draft({ViolationField.violationType: type}),
          ),
          isTrue,
          reason: 'type $type',
        );
      }
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.subscriptionNumber,
          draft({ViolationField.violationType: ViolationType.waterSpraying}),
        ),
        isFalse,
      );
    });

    test('type 9 water reference is optional with another water source', () {
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.waterReference,
          draft({
            ViolationField.violationType: ViolationType.sewageStealth,
            ViolationField.hasOtherWaterSource: true,
          }, category: ViolationCategory.encroachment),
        ),
        isFalse,
      );
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.waterReference,
          draft({
            ViolationField.violationType: ViolationType.sewageStealth,
          }, category: ViolationCategory.encroachment),
        ),
        isTrue,
      );
    });

    test('contract sewage types always need the water violation number', () {
      for (final ViolationType type in [
        ViolationType.sewageConnectionChange,
        ViolationType.sewageContractTerms,
      ]) {
        expect(
          ViolationFieldRules.isRequired(
            ViolationField.waterReference,
            draft({ViolationField.violationType: type}),
          ),
          isTrue,
          reason: type.name,
        );
      }
    });

    test('subscriber name is optional for encroachment without subscription', () {
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.subscriberName,
          draft({
            ViolationField.violationType: ViolationType.waterStealth,
          }, category: ViolationCategory.encroachment),
        ),
        isFalse,
      );
    });

    test('consumption type is required for non residential activity', () {
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.consumptionType,
          draft({ViolationField.mainActivity: 'COMMERCIAL'}),
        ),
        isTrue,
      );
      expect(
        ViolationFieldRules.isRequired(
          ViolationField.consumptionType,
          draft({ViolationField.mainActivity: 'RESIDENTIAL'}),
        ),
        isFalse,
      );
    });
  });

  group('validate', () {
    test('empty required field returns required', () {
      expect(
        ViolationFieldRules.validate(ViolationField.offenderName, draft({})),
        FieldError.required,
      );
      expect(
        ViolationFieldRules.validate(
          ViolationField.offenderName,
          draft({ViolationField.offenderName: '   '}),
        ),
        FieldError.required,
      );
    });

    test('hidden field is never an error', () {
      expect(
        ViolationFieldRules.validate(
          ViolationField.toActivity,
          draft({ViolationField.violationType: ViolationType.meterTampering}),
        ),
        isNull,
      );
    });

    test('national id must be 14 digits and keeps leading zeros', () {
      FieldError? check(String id) => ViolationFieldRules.validate(
        ViolationField.nationalId,
        draft({
          ViolationField.identityType: 'NATIONAL_ID',
          ViolationField.nationalId: id,
        }),
      );
      expect(check('02807151234567'), isNull);
      expect(check('2807151234567'), FieldError.nationalIdLength);
      expect(check('0280715123456A'), FieldError.nationalIdLength);
    });

    test('offender name must be quadruple', () {
      expect(
        ViolationFieldRules.validate(
          ViolationField.offenderName,
          draft({ViolationField.offenderName: 'محمد أحمد علي'}),
        ),
        FieldError.nameNotQuadruple,
      );
    });

    test('water stealth name needs 15 characters', () {
      expect(
        ViolationFieldRules.validate(
          ViolationField.offenderName,
          draft({
            ViolationField.violationType: ViolationType.waterStealth,
            ViolationField.offenderName: 'علي حسن طه نور',
          }, category: ViolationCategory.encroachment),
        ),
        FieldError.nameTooShort,
      );
    });

    test('start date older than 36 months is rejected', () {
      FieldError? check(DateTime date) => ViolationFieldRules.validate(
        ViolationField.waterUsageStartDate,
        draft({ViolationField.waterUsageStartDate: date}),
        now: now,
      );
      expect(check(DateTime(2024, 1, 1)), isNull);
      expect(check(DateTime(2023, 12, 24)), isNull);
      expect(check(DateTime(2023, 12, 23)), FieldError.startDateTooOld);
      expect(check(DateTime(2027, 1, 1)), FieldError.startDateInFuture);
    });

    test('optional phone is checked only when filled', () {
      expect(
        ViolationFieldRules.validate(ViolationField.phone, draft({})),
        isNull,
      );
      expect(
        ViolationFieldRules.validate(
          ViolationField.phone,
          draft({ViolationField.phone: '0101234'}),
        ),
        FieldError.invalidPhone,
      );
    });
  });

  group('steps', () {
    test('firstInvalid returns the first broken field in order', () {
      expect(
        ViolationFieldRules.firstInvalid(
          RecordingStep.description,
          draft({ViolationField.isCut: false}),
        ),
        ViolationField.noCutReason,
      );
    });

    test('dummy drafts are valid before their current step', () {
      for (final ViolationDraft item in ViolationDraft.dummyList) {
        if (item.id == '27') continue;
        expect(
          ViolationFieldRules.firstInvalidStep(item, before: item.currentStep),
          isNull,
          reason: 'draft ${item.id}',
        );
      }
    });

    test('draft 27 without photos goes back to the media step', () {
      final ViolationDraft item = ViolationDraft.dummyList.firstWhere(
        (element) => element.id == '27',
      );
      expect(
        ViolationFieldRules.firstInvalidStep(item, before: item.currentStep),
        RecordingStep.media,
      );
    });
  });
}
