import '../entities/violation_item.dart';
import 'violation_category.dart';
import 'violation_stage.dart';

enum ViolationFilter {
  all,
  encroachment,
  contractViolation,
  returned,
  drafts,
  notSynced,
  paid;

  bool matches(ViolationItem item) => switch (this) {
    all => true,
    encroachment => item.category == ViolationCategory.encroachment,
    contractViolation => item.category == ViolationCategory.contractViolation,
    returned => item.stage == ViolationStage.returned,
    drafts => item.stage == ViolationStage.draft,
    notSynced => item.stage == ViolationStage.notSynced,
    paid =>
      item.stage == ViolationStage.reconciled ||
          item.stage == ViolationStage.removal,
  };
}
