import 'violation_category.dart';

enum ViolationType {
  waterStealth(1, ViolationCategory.encroachment),
  activityChange(2, ViolationCategory.contractViolation),
  meterTampering(3, ViolationCategory.contractViolation),
  meterRemoval(4, ViolationCategory.contractViolation),
  waterConnectionChange(5, ViolationCategory.contractViolation),
  neighborHouse(6, ViolationCategory.contractViolation),
  extraFloor(7, ViolationCategory.contractViolation),
  waterSpraying(8, ViolationCategory.contractViolation),
  sewageStealth(9, ViolationCategory.encroachment),
  sewageConnectionChange(10, ViolationCategory.contractViolation),
  sewageContractTerms(11, ViolationCategory.contractViolation),
  meterRelocation(12, ViolationCategory.contractViolation);

  const ViolationType(this.code, this.category);

  final int code;
  final ViolationCategory category;

  static List<ViolationType> optionsFor(
    ViolationCategory category,
    Object? subService,
  ) => [
    for (final ViolationType type in values)
      if (type.category == category &&
          (category == ViolationCategory.encroachment ||
              type.subService == subService ||
              (subService == 'INDUSTRIAL_SEWAGE' &&
                  type.subService == 'SEWAGE')))
        type,
  ];

  String? get subService => switch (this) {
    waterStealth || sewageStealth => null,
    sewageConnectionChange || sewageContractTerms => 'SEWAGE',
    _ => 'WATER',
  };

  static ViolationType? fromCode(int? code) {
    for (final ViolationType type in values) {
      if (type.code == code) return type;
    }
    return null;
  }

  bool get requiresSubscription => switch (this) {
    activityChange ||
    meterTampering ||
    meterRemoval ||
    neighborHouse ||
    extraFloor ||
    meterRelocation => true,
    _ => false,
  };

  bool get needsWaterReference =>
      this == sewageStealth ||
      this == sewageConnectionChange ||
      this == sewageContractTerms;

  bool get changesDiameter =>
      this == waterConnectionChange || this == sewageConnectionChange;

  bool get hasViolatingFloor =>
      this == waterStealth || this == extraFloor || this == sewageStealth;

  bool get documentsOptional =>
      this == sewageStealth || this == sewageConnectionChange;
}
