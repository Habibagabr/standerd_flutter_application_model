import '../../../l10n/app_localizations.dart';
import '../../domain/enums/violation_filter.dart';

export '../../domain/enums/violation_filter.dart';

extension ViolationFilterUi on ViolationFilter {
  String label(AppLocalizations tr) => switch (this) {
    ViolationFilter.all => tr.filterAll,
    ViolationFilter.encroachment => tr.categoryEncroachment,
    ViolationFilter.contractViolation => tr.filterContractViolations,
    ViolationFilter.returned => tr.stageReturned,
    ViolationFilter.drafts => tr.filterDrafts,
    ViolationFilter.notSynced => tr.stageNotSynced,
    ViolationFilter.paid => tr.filterPaid,
  };
}
