import '../../../l10n/app_localizations.dart';
import '../../domain/enums/violation_type.dart';

export '../../domain/enums/violation_type.dart';

extension ViolationTypeUi on ViolationType {
  String? description(AppLocalizations tr) => switch (this) {
    ViolationType.waterStealth => tr.violationTypeWaterStealthDescription,
    ViolationType.sewageStealth => tr.violationTypeSewageStealthDescription,
    _ => null,
  };

  String label(AppLocalizations tr) => switch (this) {
    ViolationType.waterStealth => tr.violationTypeWaterStealth,
    ViolationType.activityChange => tr.violationTypeActivityChange,
    ViolationType.meterTampering => tr.violationTypeMeterTampering,
    ViolationType.meterRemoval => tr.violationTypeMeterRemoval,
    ViolationType.waterConnectionChange => tr.violationTypeWaterConnectionChange,
    ViolationType.neighborHouse => tr.violationTypeNeighborHouse,
    ViolationType.extraFloor => tr.violationTypeExtraFloor,
    ViolationType.waterSpraying => tr.violationTypeWaterSpraying,
    ViolationType.sewageStealth => tr.violationTypeSewageStealth,
    ViolationType.sewageConnectionChange => tr.violationTypeSewageConnectionChange,
    ViolationType.sewageContractTerms => tr.violationTypeSewageContractTerms,
    ViolationType.meterRelocation => tr.violationTypeMeterRelocation,
  };
}
