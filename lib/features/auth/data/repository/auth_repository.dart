import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/cache/cache_helper.dart';
import '../../../../core/config/auth_config.dart';
import '../../../../core/network/network.dart';
import '../models/auth_contact.dart';
import '../models/auth_options.dart';
import '../models/branch.dart';
import '../models/otp_channel.dart';
import '../models/otp_session.dart';
import '../models/signup_result.dart';
import '../models/user_data.dart';

class AuthRepository {
  AuthRepository({required this._tokenManager, AuthOptions? options})
    : _options = options ?? AuthOptions(AuthConfig.defaults);

  final TokenManager _tokenManager;

  /// What the env turned on: sign-up checks, OTP channels.
  final AuthOptions _options;

  /// The code the demo accepts until the API exists.
  static const String demoOtp = '123456';

  /// The user saved by the last login, or null when logged out. Read on
  /// launch so the app opens logged in with the same role.
  UserData? get cachedUser {
    final String? json = CacheHelper.getUserData();
    if (json == null) return null;
    try {
      return UserData.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      // Saved by an older app version with other fields: log in again.
      CacheHelper.removeUserData();
      return null;
    }
  }

  /// The email / phone of the last user to log in on this phone, the one
  /// they logged in with first. Kept after logout, so "forgot password" can
  /// offer them (masked).
  List<AuthContact> get lastContacts {
    final String? json = CacheHelper.getLastContacts();
    if (json == null) return const [];
    try {
      return [
        for (final Object? item in jsonDecode(json) as List<Object?>)
          AuthContact.fromJson(item! as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  // Every request below returns an ApiResult (never throws) and takes the
  // CancelToken of the cubit that asks: a screen cubit's own, cancelled
  // when its screen closes, or CancelScope.app. The demo bodies run in
  // ApiResult.guard; the TODOs show the real ApiClient call.

  Future<ApiResult<UserData>> login({
    required AuthContact contact,
    required String password,
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {

    const List<UserData> accounts = [
      UserData(
        id: '1',
        name: 'مسجل المخالفات',
        username: 'registrar',
        email: 'registrar@gmail.com',
        role: UserRole.registrar,
        branch: Branch(id: '1', name: 'سوهاج'),
      ),
      UserData(
        id: '2',
        name: 'مراجع المخالفات',
        username: 'reviewer',
        email: 'reviewer@gmail.com',
        role: UserRole.reviewer,
        branch: Branch(id: '1', name: 'سوهاج'),
      ),
      UserData(
        id: '3',
        name: 'مسلم الإنذارات',
        username: 'deliverer',
        email: 'deliverer@gmail.com',
        role: UserRole.warningDeliverer,
        branch: Branch(id: '2', name: 'أخميم'),
      ),
      UserData(
        id: '4',
        name: 'فريق القطع',
        username: 'cutoff',
        email: 'cutoff@gmail.com',
        role: UserRole.cutOffTeam,
        branch: Branch(id: '3', name: 'طهطا'),
      ),
      UserData(
        id: '5',
        name: 'فريق الإزالة',
        username: 'removal',
        email: 'removal@gmail.com',
        role: UserRole.removalTeam,
        branch: Branch(id: '4', name: 'جرجا'),
      ),
      UserData(
        id: '6',
        name: 'القائم بالمعاينة',
        username: 'inspector',
        email: 'inspector@gmail.com',
        role: UserRole.inspector,
        branch: Branch(id: '2', name: 'أخميم'),
      ),
      UserData(
        id: '7',
        name: 'مشرف الفرع',
        username: 'supervisor',
        email: 'supervisor@gmail.com',
        role: UserRole.branchSupervisor,
        branch: Branch(id: '1', name: 'سوهاج'),
      ),
    ];

    const String validPassword = '12345678';

    final UserData? user = switch (contact) {
      EmailContact(:final email) =>
        accounts.where((account) => account.email == email).firstOrNull,
      PhoneContact() => null,
    };
    if (user == null || password != validPassword) {
      final RequestOptions request = RequestOptions(path: ApiEndpoints.login);
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<Object?>(requestOptions: request, statusCode: 401),
      );
    }

    await _tokenManager.saveTokens(_demoTokens);
    return _loggedIn(user, contact);
  });

  Future<ApiResult<SignupResult>> signup({
    required String name,
    required AuthContact contact,
    required String password,
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.signup, {name, contact.value, password,
    // channel}, skipAuth). The answer has either the tokens and the user
    // (no check) or the OtpSession.
    switch (_options.config.signupVerification) {
      case SignupVerification.none:
        await _tokenManager.saveTokens(_demoTokens);
        return SignupComplete(
          await _loggedIn(_demoUser(contact, name: name), contact),
        );
      case SignupVerification.otp:
        _demoNames[contact] = name;
        return SignupNeedsOtp(_demoSession(OtpPurpose.signup, contact));
    }
  });

  /// Sends a code to [contact] to reset the password
  /// (`forgotPasswordMethod: otp`).
  Future<ApiResult<OtpSession>> requestPasswordReset(
    AuthContact contact, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.forgotPassword, {contact.value, channel}).
    return _demoSession(OtpPurpose.resetPassword, contact);
  });

  /// Has the server send a reset link to [contact]
  /// (`forgotPasswordMethod: link`). The password is changed from the link.
  Future<ApiResult<void>> requestPasswordResetLink(
    AuthContact contact, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.forgotPassword, {contact.value,
    // method: link}, parse: ApiClient.ignoreBody).
  });

  /// Sends a new code for [session], by [channel] when given (e.g. WhatsApp
  /// instead of SMS).
  Future<ApiResult<OtpSession>> resendOtp(
    OtpSession session, {
    required CancelToken cancelToken,
    OtpChannel? channel,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.resendOtp, {session.id, channel.id}).
    return session.copyWith(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      channel: channel,
    );
  });

  /// Confirms a new account with [code] and logs the user in.
  Future<ApiResult<UserData>> verifySignup(
    OtpSession session,
    String code, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.verifyOtp, {session.id, code}); the
    // answer has the tokens and the user, like login.
    _checkDemoCode(code);
    await _tokenManager.saveTokens(_demoTokens);
    final AuthContact contact = session.contact;
    return _loggedIn(_demoUser(contact, name: _demoNames[contact]), contact);
  });

  /// Checks [code] and returns a one-time token that allows
  /// [resetPassword].
  Future<ApiResult<String>> verifyPasswordReset(
    OtpSession session,
    String code, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.verifyOtp, {session.id, code}) → token.
    _checkDemoCode(code);
    return 'demo-reset-token';
  });

  Future<ApiResult<void>> resetPassword({
    required String resetToken,
    required String newPassword,
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.resetPassword, {resetToken, newPassword},
    // parse: ApiClient.ignoreBody).
  });

  /// Asks the server for a token that allows logging in with biometrics on
  /// this phone (kept behind the fingerprint / face, never the password).
  Future<ApiResult<String>> createBiometricToken(
    UserData user, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.biometricEnable) → {biometric_token}.
    // Demo: the token carries the user, as the server would know it.
    return '$_demoBiometricPrefix${jsonEncode(user.toJson())}';
  });

  /// Logs in with a token from [createBiometricToken]. A 401 means the
  /// server revoked it.
  Future<ApiResult<UserData>> loginWithBiometricToken(
    String token, {
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.post(ApiEndpoints.biometricLogin, {token}, skipAuth); the
    // answer has the tokens and the user, like login.
    if (!token.startsWith(_demoBiometricPrefix)) {
      final RequestOptions request = RequestOptions(
        path: ApiEndpoints.biometricLogin,
      );
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<Object?>(requestOptions: request, statusCode: 401),
      );
    }
    final UserData user = UserData.fromJson(
      jsonDecode(token.substring(_demoBiometricPrefix.length))
          as Map<String, dynamic>,
    );
    await _tokenManager.saveTokens(_demoTokens);
    await CacheHelper.setUserData(jsonEncode(user.toJson()));
    return user;
  });

  /// Tells the server to forget this phone's biometric token. Fire and
  /// forget: the phone forgets it either way.
  Future<ApiResult<void>> revokeBiometricToken({
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    // TODO: _api.delete(ApiEndpoints.biometricEnable,
    // parse: ApiClient.ignoreBody).
  });

  static const String _demoBiometricPrefix = 'demo-biometric:';

  /// Logged out on this phone even if telling the server fails.
  Future<void> logout() async {
    // TODO: _api.post(ApiEndpoints.logout, cancelToken: CancelScope.app,
    // parse: ApiClient.ignoreBody), then clear whatever the result.
    await clearSession();
  }

  /// Forgets the user and the tokens. Used on logout and when the server
  /// ends the session (a 401 the token strategy cannot fix). The last
  /// contacts stay, for "forgot password".
  Future<void> clearSession() async {
    await _tokenManager.clear();
    await CacheHelper.removeUserData();
  }

  /// Saves [user], and remembers how they logged in ([contact] first, then
  /// the user's other email / phone).
  Future<UserData> _loggedIn(UserData user, AuthContact contact) async {
    await CacheHelper.setUserData(jsonEncode(user.toJson()));
    final String? phone = user.phone;
    final List<AuthContact> contacts = {
      contact,
      if (user.email.isNotEmpty) EmailContact(user.email),
      if (phone != null && phone.isNotEmpty) PhoneContact.parse(phone),
    }.toList();
    await CacheHelper.setLastContacts(
      jsonEncode([for (final c in contacts) c.toJson()]),
    );
    return user;
  }

  // ---- Demo, until the API exists ----

  final Map<AuthContact, String> _demoNames = {};

  static UserData _demoUser(AuthContact contact, {String? name}) =>
      switch (contact) {
        EmailContact(:final email) => UserData(
          id: '1',
          name: name ?? email.split('@').first,
          email: email,
          role: UserRole.registrar,
        ),
        PhoneContact() => UserData(
          id: '1',
          name: name ?? contact.masked,
          phone: contact.value,
          role: UserRole.registrar,
        ),
      };


  OtpSession _demoSession(OtpPurpose purpose, AuthContact contact) =>
      OtpSession(
        id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
        purpose: purpose,
        contact: contact,
        channel: _options.channelsFor(contact).first,
      );

  /// A wrong code fails the way the API would: 422.
  static void _checkDemoCode(String code) {
    if (code == demoOtp) return;
    final RequestOptions request = RequestOptions(path: '/auth/verify-otp');
    throw DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response<Object?>(requestOptions: request, statusCode: 422),
    );
  }

  /// Stands in for the login response until the API exists.
  static const AuthTokens _demoTokens = AuthTokens(
    accessToken: 'demo-access-token',
    refreshToken: 'demo-refresh-token',
  );
}
