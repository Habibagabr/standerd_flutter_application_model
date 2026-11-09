import 'package:biometric_storage/biometric_storage.dart';
import 'package:flutter/foundation.dart';

/// What reading the vault gave.
sealed class VaultRead {
  const VaultRead();
}

/// The fingerprint / face matched.
final class VaultUnlocked extends VaultRead {
  const VaultUnlocked(this.secret);

  final String secret;
}

/// Nothing to read although something was saved: the phone's fingerprints
/// or faces changed (or were all removed) since, which makes the system
/// throw the protected key away.
final class VaultBiometricsChanged extends VaultRead {
  const VaultBiometricsChanged();
}

/// The user closed the prompt.
final class VaultCancelled extends VaultRead {
  const VaultCancelled();
}

/// Too many failed tries, or another error: try again later.
final class VaultFailed extends VaultRead {
  const VaultFailed(this.reason);

  final Object reason;
}

/// Whether this phone can use biometrics now.
enum BiometricAvailability {
  available,

  /// Has the hardware, but no fingerprint / face is set up.
  notEnrolled,

  /// No biometric hardware, or not usable now.
  unavailable,
}

/// Texts of the system prompt, in the app's language.
@immutable
class BiometricPromptTexts {
  const BiometricPromptTexts({required this.title, required this.cancel});

  final String title;
  final String cancel;
}

/// A secret that can only be read after a fingerprint / face check, and
/// that the system destroys when the enrolled biometrics change.
abstract interface class BiometricVault {
  Future<BiometricAvailability> availability();

  /// Saves [secret]; may show the prompt. Throws when the user cancels.
  Future<void> save(String secret, BiometricPromptTexts texts);

  /// [expectsSecret]: something was saved before, so finding nothing means
  /// the biometrics changed (not "never turned on").
  Future<VaultRead> read(
    BiometricPromptTexts texts, {
    required bool expectsSecret,
  });

  Future<void> clear();
}

/// The real vault: Android Keystore (key invalidated by a new enrollment)
/// and the iOS Keychain with `.biometryCurrentSet`.
class BiometricStorageVault implements BiometricVault {
  static const String _name = 'biometric_credential';

  BiometricStorage get _storage => BiometricStorage();

  Future<BiometricStorageFile> _file() => _storage.getStorage(
    _name,
    options: StorageFileInitOptions(
      // A fingerprint / face, not the phone PIN.
      androidBiometricOnly: true,
      darwinBiometricOnly: true,
    ),
  );

  PromptInfo _prompt(BiometricPromptTexts texts) => PromptInfo(
    androidPromptInfo: AndroidPromptInfo(
      title: texts.title,
      negativeButton: texts.cancel,
      confirmationRequired: false,
    ),
    iosPromptInfo: IosPromptInfo(
      saveTitle: texts.title,
      accessTitle: texts.title,
    ),
  );

  @override
  Future<BiometricAvailability> availability() async {
    try {
      return switch (await _storage.canAuthenticate()) {
        CanAuthenticateResponse.success => BiometricAvailability.available,
        CanAuthenticateResponse.errorNoBiometricEnrolled =>
          BiometricAvailability.notEnrolled,
        _ => BiometricAvailability.unavailable,
      };
    } catch (_) {
      return BiometricAvailability.unavailable;
    }
  }

  @override
  Future<void> save(String secret, BiometricPromptTexts texts) async =>
      (await _file()).write(secret, promptInfo: _prompt(texts));

  @override
  Future<VaultRead> read(
    BiometricPromptTexts texts, {
    required bool expectsSecret,
  }) async {
    if (await availability() != BiometricAvailability.available) {
      // All fingerprints / faces were removed.
      return expectsSecret
          ? const VaultBiometricsChanged()
          : const VaultFailed('unavailable');
    }
    try {
      final String? secret = await (await _file()).read(
        promptInfo: _prompt(texts),
      );
      if (secret == null || secret.isEmpty) {
        return expectsSecret
            ? const VaultBiometricsChanged()
            : const VaultFailed('empty');
      }
      return VaultUnlocked(secret);
    } on AuthException catch (e) {
      return switch (e.code) {
        AuthExceptionCode.userCanceled ||
        AuthExceptionCode.canceled => const VaultCancelled(),
        _ => VaultFailed(e),
      };
    } catch (e) {
      return VaultFailed(e);
    }
  }

  @override
  Future<void> clear() async {
    try {
      await (await _file()).delete();
    } catch (_) {
      // Already gone (e.g. invalidated by the system).
    }
  }
}
