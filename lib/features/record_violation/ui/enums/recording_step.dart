import '../../../../l10n/app_localizations.dart';
import '../../domain/enums/recording_step.dart';

export '../../domain/enums/recording_step.dart';

extension RecordingStepUi on RecordingStep {
  String title(AppLocalizations tr) => switch (this) {
    RecordingStep.type => tr.stepType,
    RecordingStep.location => tr.stepLocation,
    RecordingStep.offender => tr.stepOffender,
    RecordingStep.building => tr.stepBuilding,
    RecordingStep.constructions => tr.stepConstructions,
    RecordingStep.description => tr.stepDescription,
    RecordingStep.media => tr.stepMedia,
    RecordingStep.discoverer => tr.stepDiscoverer,
    RecordingStep.review => tr.stepReview,
  };
}
