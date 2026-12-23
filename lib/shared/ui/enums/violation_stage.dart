import '../../../l10n/app_localizations.dart';
import '../../domain/enums/violation_stage.dart';
import '../tokens/app_tone.dart';

export '../../domain/enums/violation_stage.dart';

class ViolationStageLabel implements ToneLabel {
  const ViolationStageLabel(this.stage);

  final ViolationStage stage;

  @override
  AppTone get tone => switch (stage) {
    ViolationStage.draft => AppTone.neutral,
    ViolationStage.notSynced => AppTone.warning,
    ViolationStage.returned => AppTone.danger,
    ViolationStage.inReview => AppTone.warning,
    ViolationStage.firstWarning => AppTone.info,
    ViolationStage.secondWarning => AppTone.info,
    ViolationStage.cutOff => AppTone.warning,
    ViolationStage.legalAffairs => AppTone.info,
    ViolationStage.reconciled => AppTone.success,
    ViolationStage.removal => AppTone.success,
  };

  @override
  String label(AppLocalizations tr) => switch (stage) {
    ViolationStage.draft => tr.stageDraft,
    ViolationStage.notSynced => tr.stageNotSynced,
    ViolationStage.returned => tr.stageReturned,
    ViolationStage.inReview => tr.stageInReview,
    ViolationStage.firstWarning => tr.stageFirstWarning,
    ViolationStage.secondWarning => tr.stageSecondWarning,
    ViolationStage.cutOff => tr.stageCutOff,
    ViolationStage.legalAffairs => tr.stageLegalAffairs,
    ViolationStage.reconciled => tr.stageReconciled,
    ViolationStage.removal => tr.stageRemoval,
  };
}

extension ViolationStageUi on ViolationStage {
  ViolationStageLabel get toneLabel => ViolationStageLabel(this);
}
