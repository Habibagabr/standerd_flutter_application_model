import '../../../l10n/app_localizations.dart';
import '../../domain/enums/violation_category.dart';
import '../tokens/app_tone.dart';

export '../../domain/enums/violation_category.dart';

class ViolationCategoryLabel implements ToneLabel {
  const ViolationCategoryLabel(this.category);

  final ViolationCategory category;

  @override
  AppTone get tone => switch (category) {
    ViolationCategory.encroachment => AppTone.danger,
    ViolationCategory.contractViolation => AppTone.info,
  };

  @override
  String label(AppLocalizations tr) => switch (category) {
    ViolationCategory.encroachment => tr.categoryEncroachment,
    ViolationCategory.contractViolation => tr.categoryContractViolation,
  };
}

extension ViolationCategoryUi on ViolationCategory {
  ViolationCategoryLabel get toneLabel => ViolationCategoryLabel(this);
}
