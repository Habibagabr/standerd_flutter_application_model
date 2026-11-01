import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

extension LocalizationExtension on BuildContext {
  /// Translated strings: `context.tr.login`.
  AppLocalizations get tr => AppLocalizations.of(this);
}
