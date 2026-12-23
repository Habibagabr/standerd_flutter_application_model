import '../../../l10n/app_localizations.dart';
import '../tokens/app_tone.dart';

/// The state of a field team's task (warning delivery, cut-off, removal,
/// inspection) as the team member sees it.
enum TaskStatus implements ToneLabel {
  assigned(AppTone.warning),
  unassigned(AppTone.info),
  delivered(AppTone.success),
  executed(AppTone.success),
  cutOff(AppTone.success),
  removed(AppTone.success),

  /// Could not be done (e.g. the property was closed).
  failed(AppTone.info),
  overdue(AppTone.danger);

  const TaskStatus(this.tone);

  @override
  final AppTone tone;

  @override
  String label(AppLocalizations tr) => switch (this) {
    assigned => tr.taskAssigned,
    unassigned => tr.taskUnassigned,
    delivered => tr.taskDelivered,
    executed => tr.taskExecuted,
    cutOff => tr.taskCutOff,
    removed => tr.taskRemoved,
    failed => tr.taskFailed,
    overdue => tr.taskOverdue,
  };
}
