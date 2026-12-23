import '../../../l10n/app_localizations.dart';
import '../tokens/app_tone.dart';

/// An offline operation on the sync screen ("عمليات لم تُرسل").
enum SyncStatus implements ToneLabel {
  pending(AppTone.warning),

  /// The server refused it; the reason goes in StatusPill's `detail`.
  rejected(AppTone.danger),
  sent(AppTone.success);

  const SyncStatus(this.tone);

  @override
  final AppTone tone;

  @override
  String label(AppLocalizations tr) => switch (this) {
    pending => tr.syncPending,
    rejected => tr.syncRejected,
    sent => tr.syncSent,
  };
}
