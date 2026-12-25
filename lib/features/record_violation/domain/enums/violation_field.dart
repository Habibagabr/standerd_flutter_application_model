import 'field_kind.dart';
import 'recording_step.dart';

enum ViolationField {
  subService(FieldKind.choice, RecordingStep.type),
  violationType(FieldKind.choice, RecordingStep.type),
  waterReference(FieldKind.text, RecordingStep.type),
  hasOtherWaterSource(FieldKind.yesNo, RecordingStep.type),
  waterConnectionDiameter(FieldKind.dropdown, RecordingStep.type),

  sector(FieldKind.dropdown, RecordingStep.location),
  branch(FieldKind.dropdown, RecordingStep.location),
  group(FieldKind.dropdown, RecordingStep.location),
  area(FieldKind.dropdown, RecordingStep.location),
  nearestRoute(FieldKind.text, RecordingStep.location),
  residentialBlock(FieldKind.dropdown, RecordingStep.location),
  street(FieldKind.dropdown, RecordingStep.location),
  building(FieldKind.dropdown, RecordingStep.location),
  geoLocation(FieldKind.geoLocation, RecordingStep.location),

  customerType(FieldKind.dropdown, RecordingStep.offender),
  subscriptionNumber(FieldKind.subscription, RecordingStep.offender),
  offenderName(FieldKind.text, RecordingStep.offender),
  facilityName(FieldKind.text, RecordingStep.offender),
  address(FieldKind.text, RecordingStep.offender),
  meterStatus(FieldKind.dropdown, RecordingStep.offender),
  subscriberName(FieldKind.text, RecordingStep.offender),
  beneficiaryName(FieldKind.text, RecordingStep.offender),
  identityType(FieldKind.dropdown, RecordingStep.offender),
  nationalId(FieldKind.number, RecordingStep.offender),
  phone(FieldKind.phone, RecordingStep.offender),
  needsNationalIdInquiry(FieldKind.yesNo, RecordingStep.offender),
  isInstallment(FieldKind.yesNo, RecordingStep.offender),

  mainActivity(FieldKind.dropdown, RecordingStep.building),
  subActivity(FieldKind.dropdown, RecordingStep.building),
  toActivity(FieldKind.dropdown, RecordingStep.building),
  consumptionType(FieldKind.dropdown, RecordingStep.building),
  connectionDiameter(FieldKind.dropdown, RecordingStep.building),
  mainLineDiameter(FieldKind.dropdown, RecordingStep.building),
  toDiameter(FieldKind.dropdown, RecordingStep.building),
  modificationStatus(FieldKind.dropdown, RecordingStep.building),
  meterReading(FieldKind.number, RecordingStep.building),
  buildingDescription(FieldKind.text, RecordingStep.building),
  unitArea(FieldKind.number, RecordingStep.building),
  floorsCount(FieldKind.number, RecordingStep.building),
  violatingFloor(FieldKind.dropdown, RecordingStep.building),
  fromFloor(FieldKind.dropdown, RecordingStep.building),
  toFloor(FieldKind.dropdown, RecordingStep.building),
  fromHouse(FieldKind.text, RecordingStep.building),
  toHouse(FieldKind.text, RecordingStep.building),
  consumptionDeductionReason(FieldKind.dropdown, RecordingStep.building),
  deductionSubscriptionNumber(FieldKind.number, RecordingStep.building),
  waterUsageStartDate(FieldKind.date, RecordingStep.building),
  connectionRemovalDate(FieldKind.date, RecordingStep.building),
  collectorName(FieldKind.text, RecordingStep.building),
  sewageServiceStatus(FieldKind.choice, RecordingStep.building),
  buildingsCalculatedBefore(FieldKind.yesNo, RecordingStep.building),
  calculateSewageConsumption(FieldKind.yesNo, RecordingStep.building),

  constructionLines(FieldKind.custom, RecordingStep.constructions),

  isCut(FieldKind.yesNo, RecordingStep.description),
  noCutReason(FieldKind.dropdown, RecordingStep.description),
  notes(FieldKind.longText, RecordingStep.description),

  photos(FieldKind.custom, RecordingStep.media),
  documents(FieldKind.custom, RecordingStep.media),

  discovererName(FieldKind.text, RecordingStep.discoverer),
  editor(FieldKind.dropdown, RecordingStep.discoverer),
  payerCategory(FieldKind.dropdown, RecordingStep.discoverer),
  payer(FieldKind.dropdown, RecordingStep.discoverer),

  signature(FieldKind.custom, RecordingStep.review);

  const ViolationField(this.kind, this.step);

  final FieldKind kind;
  final RecordingStep step;

  ViolationField? get parent => switch (this) {
    violationType => subService,
    branch => sector,
    area => group,
    residentialBlock => area,
    street => residentialBlock,
    building => street,
    subActivity => mainActivity,
    payer => payerCategory,
    _ => null,
  };
}
