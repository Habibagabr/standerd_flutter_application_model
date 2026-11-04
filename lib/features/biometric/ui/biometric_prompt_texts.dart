import 'package:flutter/widgets.dart';

import '../../../core/extensions/localization_extension.dart';
import '../data/biometric_vault.dart';

extension BiometricPromptTextsContext on BuildContext {
  /// The system prompt's texts in the app's language.
  BiometricPromptTexts get biometricPrompt =>
      BiometricPromptTexts(title: tr.biometricPromptTitle, cancel: tr.cancel);
}
