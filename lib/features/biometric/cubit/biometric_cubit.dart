import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/config/biometric_config.dart';
import '../../../core/network/api/api_result.dart';
import '../../../core/network/api/cancel_scope.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/data/models/user_data.dart';
import '../../auth/data/repository/auth_repository.dart';
import '../data/biometric_vault.dart';
import 'biometric_state.dart';

/// Biometric login and the app lock.
///
/// - Off in `config/<env>.json`: nothing happens, nothing is shown.
/// - The user turns it on ([enable]) while logged in: the server's
///   biometric token is saved in the [BiometricVault].
/// - Logged out: "Log in with biometrics" ([loginWithBiometrics]).
/// - Back after [BiometricConfig.lockAfter] in the background, or on a cold
///   start: locked until [unlock] (the current screen stays underneath).
/// - The phone's biometrics changed: the vault comes back empty; biometric
///   login is turned off, the user is logged out and must use the password
///   ([BiometricNotice.changed]).
class BiometricCubit extends Cubit<BiometricState> {
  BiometricCubit({
    required this.config,
    required this._vault,
    required this._repository,
    required this._auth,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const BiometricState());

  final BiometricConfig config;
  final BiometricVault _vault;
  final AuthRepository _repository;
  final AuthCubit _auth;
  final DateTime Function() _clock;

  StreamSubscription<AuthState>? _authChanges;
  DateTime? _hiddenAt;

  /// Call once at start-up: a logged-in user with biometrics on starts
  /// locked.
  Future<void> init() async {
    if (!config.enabled) return;
    final BiometricAvailability availability = await _vault.availability();
    final bool enabled = CacheHelper.getBiometricEnabled();
    emit(
      state.copyWith(
        isSupported: availability != BiometricAvailability.unavailable,
        isEnabled: enabled,
        isLocked: enabled && _auth.isLoggedIn,
      ),
    );
    _authChanges ??= _auth.stream.listen((auth) {
      // Logged out: nothing to protect.
      if (auth is Unauthenticated && state.isLocked) {
        emit(state.copyWith(isLocked: false));
      }
    });
  }

  bool get _canLock => config.enabled && state.isEnabled && _auth.isLoggedIn;

  /// The app went to the background.
  void appHidden() => _hiddenAt ??= _clock();

  /// The app is back: locks it if it was away for [BiometricConfig.lockAfter]
  /// or longer.
  void appShown() {
    final DateTime? hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null || state.isLocked || !_canLock) return;
    if (_clock().difference(hiddenAt) >= config.lockAfter) {
      emit(state.copyWith(isLocked: true));
    }
  }

  /// Shows the prompt; the lock opens on a match.
  Future<void> unlock(BiometricPromptTexts texts) async {
    if (!state.isLocked || state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    final VaultRead result = await _vault.read(texts, expectsSecret: true);
    switch (result) {
      case VaultUnlocked():
        emit(state.copyWith(isBusy: false, isLocked: false));
      case VaultBiometricsChanged():
        await _biometricsChanged();
      case VaultCancelled():
        emit(state.copyWith(isBusy: false));
      case VaultFailed():
        _notice(BiometricNotice.failed);
    }
  }

  /// Leaves the lock screen for the login screen.
  Future<void> usePassword() async {
    emit(state.copyWith(isLocked: false));
    await _auth.logout();
  }

  /// Turns on biometric login for the logged-in user; shows the prompt to
  /// confirm. False when it did not happen (cancelled, not set up).
  Future<bool> enable(BiometricPromptTexts texts) async {
    final UserData? user = _auth.user;
    if (!config.enabled || user == null || state.isBusy) return false;
    final BiometricAvailability availability = await _vault.availability();
    if (availability != BiometricAvailability.available) {
      _notice(
        availability == BiometricAvailability.notEnrolled
            ? BiometricNotice.notEnrolled
            : BiometricNotice.failed,
      );
      return false;
    }
    emit(state.copyWith(isBusy: true));
    final ApiResult<String> token = await _repository.createBiometricToken(
      user,
      cancelToken: CancelScope.app,
    );
    if (token case ApiFailure(:final failure)) {
      _notice(BiometricNotice.failed, message: failure.message);
      return false;
    }
    try {
      await _vault.save(token.dataOrNull!, texts);
      await CacheHelper.setBiometricEnabled(true);
      emit(state.copyWith(isBusy: false, isEnabled: true, isSupported: true));
      return true;
    } catch (_) {
      // The user cancelled the prompt.
      emit(state.copyWith(isBusy: false));
      return false;
    }
  }

  /// Turns biometric login and the app lock off.
  Future<void> disable() async {
    await _turnOff();
    unawaited(_repository.revokeBiometricToken(cancelToken: CancelScope.app));
    emit(state.copyWith(isEnabled: false, isLocked: false));
  }

  /// Logs in with the fingerprint / face instead of the password.
  Future<void> loginWithBiometrics(BiometricPromptTexts texts) async {
    if (!state.canLogin || state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    final VaultRead result = await _vault.read(texts, expectsSecret: true);
    switch (result) {
      case VaultUnlocked(:final secret):
        switch (await _repository.loginWithBiometricToken(
          secret,
          cancelToken: CancelScope.app,
        )) {
          case ApiSuccess(data: final UserData user):
            emit(state.copyWith(isBusy: false));
            _auth.loggedIn(user);
          case ApiFailure(:final failure) when failure.isUnauthorized:
            await _turnOff();
            emit(state.copyWith(isEnabled: false));
            _notice(BiometricNotice.revoked);
          case ApiFailure(:final failure):
            _notice(BiometricNotice.failed, message: failure.message);
        }
      case VaultBiometricsChanged():
        await _biometricsChanged();
      case VaultCancelled():
        emit(state.copyWith(isBusy: false));
      case VaultFailed():
        _notice(BiometricNotice.failed);
    }
  }

  /// The handling of a biometric change: whoever unlocks now may not be
  /// the user who turned it on. Biometric login goes off, the session
  /// ends, and only the password lets them in (and turn it on again).
  Future<void> _biometricsChanged() async {
    await _turnOff();
    unawaited(_repository.revokeBiometricToken(cancelToken: CancelScope.app));
    emit(state.copyWith(isEnabled: false, isLocked: false));
    // Logged out first, so the login screen is there under the message.
    if (_auth.isLoggedIn) await _auth.logout();
    _notice(BiometricNotice.changed);
  }

  Future<void> _turnOff() async {
    await _vault.clear();
    await CacheHelper.setBiometricEnabled(false);
  }

  void _notice(BiometricNotice notice, {String? message}) {
    if (isClosed) return;
    emit(
      state.copyWith(
        isBusy: false,
        notice: notice,
        noticeCount: state.noticeCount + 1,
        message: message,
      ),
    );
  }

  @override
  Future<void> close() {
    _authChanges?.cancel();
    return super.close();
  }
}
