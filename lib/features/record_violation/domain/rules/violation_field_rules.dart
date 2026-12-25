import '../../../../shared/domain/enums/violation_category.dart';
import '../../../../shared/domain/enums/violation_type.dart';
import '../entities/violation_draft.dart';
import '../enums/field_error.dart';
import '../enums/recording_step.dart';
import '../enums/violation_field.dart';

abstract final class ViolationFieldRules {
  static const int _maxStartDateMonths = 36;
  static const int _waterStealthMinNameLength = 15;

  static bool isVisible(ViolationField field, ViolationDraft draft) {
    final ViolationType? type = draft.type;
    return switch (field) {
      ViolationField.subService =>
        draft.category == ViolationCategory.contractViolation,
      ViolationField.waterReference => type?.needsWaterReference ?? false,
      ViolationField.hasOtherWaterSource ||
      ViolationField.waterConnectionDiameter => type == ViolationType.sewageStealth,
      ViolationField.toActivity => type == ViolationType.activityChange,
      ViolationField.toDiameter ||
      ViolationField.modificationStatus => type?.changesDiameter ?? false,
      ViolationField.fromFloor ||
      ViolationField.toFloor => type == ViolationType.extraFloor,
      ViolationField.fromHouse ||
      ViolationField.toHouse => type == ViolationType.neighborHouse,
      ViolationField.deductionSubscriptionNumber =>
        draft.valueOf(ViolationField.consumptionDeductionReason) ==
            'METER_UNIT',
      ViolationField.noCutReason =>
        draft.valueOf(ViolationField.isCut) == false,
      _ => true,
    };
  }

  static bool isRequired(ViolationField field, ViolationDraft draft) {
    if (!isVisible(field, draft)) return false;
    final ViolationType? type = draft.type;
    return switch (field) {
      ViolationField.waterReference =>
        type != ViolationType.sewageStealth ||
            draft.valueOf(ViolationField.hasOtherWaterSource) != true,
      ViolationField.subscriptionNumber => type?.requiresSubscription ?? false,
      ViolationField.address => type == ViolationType.waterStealth,
      ViolationField.subscriberName =>
        draft.category == ViolationCategory.contractViolation ||
            _hasValue(draft.valueOf(ViolationField.subscriptionNumber)),
      ViolationField.consumptionType =>
        draft.valueOf(ViolationField.mainActivity) != 'RESIDENTIAL',
      ViolationField.violatingFloor => type?.hasViolatingFloor ?? false,
      ViolationField.documents => !(type?.documentsOptional ?? false),
      ViolationField.subService ||
      ViolationField.violationType ||
      ViolationField.waterConnectionDiameter ||
      ViolationField.sector ||
      ViolationField.branch ||
      ViolationField.group ||
      ViolationField.area ||
      ViolationField.geoLocation ||
      ViolationField.offenderName ||
      ViolationField.facilityName ||
      ViolationField.beneficiaryName ||
      ViolationField.identityType ||
      ViolationField.nationalId ||
      ViolationField.mainActivity ||
      ViolationField.subActivity ||
      ViolationField.toActivity ||
      ViolationField.connectionDiameter ||
      ViolationField.mainLineDiameter ||
      ViolationField.toDiameter ||
      ViolationField.floorsCount ||
      ViolationField.unitArea ||
      ViolationField.fromFloor ||
      ViolationField.toFloor ||
      ViolationField.fromHouse ||
      ViolationField.toHouse ||
      ViolationField.deductionSubscriptionNumber ||
      ViolationField.waterUsageStartDate ||
      ViolationField.sewageServiceStatus ||
      ViolationField.calculateSewageConsumption ||
      ViolationField.isCut ||
      ViolationField.noCutReason ||
      ViolationField.photos ||
      ViolationField.discovererName ||
      ViolationField.editor ||
      ViolationField.payerCategory ||
      ViolationField.signature => true,
      _ => false,
    };
  }

  static FieldError? validate(
    ViolationField field,
    ViolationDraft draft, {
    DateTime? now,
  }) {
    if (!isVisible(field, draft)) return null;
    final Object? value = draft.valueOf(field);
    if (!_hasValue(value)) {
      return isRequired(field, draft) ? FieldError.required : null;
    }
    return switch ((field, value)) {
      (ViolationField.offenderName, final String name) => _validateName(
        name,
        draft.type,
      ),
      (ViolationField.nationalId, final String id)
          when draft.valueOf(ViolationField.identityType) == 'NATIONAL_ID' =>
        RegExp(r'^\d{14}$').hasMatch(id) ? null : FieldError.nationalIdLength,
      (ViolationField.phone, final String phone) =>
        RegExp(r'^01\d{9}$').hasMatch(phone) ? null : FieldError.invalidPhone,
      (ViolationField.waterUsageStartDate, final DateTime date) =>
        _validateStartDate(date, now ?? DateTime.now()),
      _ => null,
    };
  }

  static bool isStepValid(
    RecordingStep step,
    ViolationDraft draft, {
    DateTime? now,
  }) => firstInvalid(step, draft, now: now) == null;

  static ViolationField? firstInvalid(
    RecordingStep step,
    ViolationDraft draft, {
    DateTime? now,
  }) {
    for (final ViolationField field in step.fields) {
      if (validate(field, draft, now: now) != null) return field;
    }
    return null;
  }

  static RecordingStep? firstInvalidStep(
    ViolationDraft draft, {
    RecordingStep? before,
    DateTime? now,
  }) {
    for (final RecordingStep step in RecordingStep.values) {
      if (step == before) return null;
      if (!isStepValid(step, draft, now: now)) return step;
    }
    return null;
  }

  static bool _hasValue(Object? value) => switch (value) {
    null => false,
    final String text => text.trim().isNotEmpty,
    final Iterable<Object?> items => items.isNotEmpty,
    _ => true,
  };

  static FieldError? _validateName(String name, ViolationType? type) {
    final String trimmed = name.trim();
    if (trimmed.split(RegExp(r'\s+')).length < 4) {
      return FieldError.nameNotQuadruple;
    }
    if (type == ViolationType.waterStealth && trimmed.length < _waterStealthMinNameLength) {
      return FieldError.nameTooShort;
    }
    return null;
  }

  static FieldError? _validateStartDate(DateTime date, DateTime now) {
    if (date.isAfter(now)) return FieldError.startDateInFuture;
    final DateTime oldest = DateTime(
      now.year,
      now.month - _maxStartDateMonths,
      now.day,
    );
    return date.isBefore(oldest) ? FieldError.startDateTooOld : null;
  }
}
