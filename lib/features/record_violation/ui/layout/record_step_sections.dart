import '../../../../l10n/app_localizations.dart';
import '../../../../shared/domain/enums/violation_category.dart';
import '../../domain/enums/recording_step.dart';
import '../../domain/enums/violation_field.dart';

typedef SectionText =
    String Function(AppLocalizations tr, ViolationCategory category);

class FieldSection {
  FieldSection(this.rows, {this.title, this.card = true});

  FieldSection.plain(List<ViolationField> fields)
    : this([
        for (final ViolationField field in fields) [field],
      ], card: false);

  final List<List<ViolationField>> rows;
  final SectionText? title;
  final bool card;

  late final List<ViolationField> fields = [
    for (final List<ViolationField> row in rows) ...row,
  ];
}

abstract final class RecordStepSections {
  static List<FieldSection> of(RecordingStep step) =>
      _sections[step] ?? const [];

  static final Map<RecordingStep, List<FieldSection>> _sections = {
    RecordingStep.type: [
      FieldSection.plain([
        ViolationField.subService,
        ViolationField.violationType,
      ]),
      FieldSection(
        [
          [ViolationField.waterReference],
          [ViolationField.hasOtherWaterSource],
          [ViolationField.waterConnectionDiameter],
        ],
        title: (tr, category) => category == ViolationCategory.encroachment
            ? tr.sectionSewageEncroachment
            : tr.sectionSewageContract,
      ),
    ],
    RecordingStep.location: [
      FieldSection.plain([
        ViolationField.sector,
        ViolationField.branch,
        ViolationField.group,
        ViolationField.area,
        ViolationField.nearestRoute,
        ViolationField.residentialBlock,
        ViolationField.street,
        ViolationField.building,
        ViolationField.geoLocation,
      ]),
    ],
    RecordingStep.offender: [
      FieldSection.plain([
        ViolationField.customerType,
        ViolationField.subscriptionNumber,
        ViolationField.offenderName,
        ViolationField.facilityName,
        ViolationField.address,
        ViolationField.meterStatus,
      ]),
      FieldSection([
        [ViolationField.subscriberName],
        [ViolationField.beneficiaryName],
        [ViolationField.identityType],
        [ViolationField.nationalId],
      ], title: (tr, _) => tr.sectionBeneficiary),
      FieldSection.plain([
        ViolationField.phone,
        ViolationField.needsNationalIdInquiry,
        ViolationField.isInstallment,
      ]),
    ],
    RecordingStep.building: [
      FieldSection([
        [ViolationField.mainActivity],
        [ViolationField.subActivity],
        [ViolationField.toActivity],
        [ViolationField.consumptionType],
      ], title: (tr, _) => tr.sectionActivity),
      FieldSection([
        [ViolationField.connectionDiameter],
        [ViolationField.mainLineDiameter],
        [ViolationField.toDiameter],
        [ViolationField.modificationStatus],
        [ViolationField.meterReading],
      ], title: (tr, _) => tr.sectionConnection),
      FieldSection([
        [ViolationField.buildingDescription],
        [ViolationField.unitArea, ViolationField.floorsCount],
        [ViolationField.violatingFloor],
        [ViolationField.fromFloor, ViolationField.toFloor],
        [ViolationField.fromHouse, ViolationField.toHouse],
      ], title: (tr, _) => tr.sectionBuilding),
      FieldSection([
        [ViolationField.consumptionDeductionReason],
        [ViolationField.deductionSubscriptionNumber],
        [ViolationField.waterUsageStartDate],
        [ViolationField.connectionRemovalDate],
        [ViolationField.collectorName],
        [ViolationField.sewageServiceStatus],
        [ViolationField.buildingsCalculatedBefore],
        [ViolationField.calculateSewageConsumption],
      ], title: (tr, _) => tr.sectionConsumption),
    ],
    RecordingStep.description: [
      FieldSection.plain([
        ViolationField.isCut,
        ViolationField.noCutReason,
        ViolationField.notes,
      ]),
    ],
    RecordingStep.discoverer: [
      FieldSection.plain([
        ViolationField.discovererName,
        ViolationField.editor,
        ViolationField.payerCategory,
        ViolationField.payer,
      ]),
    ],
  };
}
