import 'dart:convert';

import '../../../../core/cache/cache_helper.dart';
import '../../../../core/network/network.dart';
import '../models/user_data.dart';

class AuthRepository {
  AuthRepository({required this._tokenManager});

  final TokenManager _tokenManager;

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

  Future<UserData> login({
    required String email,
    required String password,
  }) async {
    // TODO: when the API is ready, take `Dio dio` in the constructor
    // (getIt<Dio>()) and replace the demo below with:
    //
    //   final response = await _dio.post<Map<String, dynamic>>(
    //     ApiEndpoints.login,
    //     data: {'email': email, 'password': password},
    //     options: Options(extra: {AuthInterceptor.skipAuth: true}),
    //   );
    //   await _tokenManager.saveTokens(AuthTokens.fromJson(response.data!));
    //   return _saveUser(UserData.fromJson(response.data!['user']));
    //
    // Demo: an email starting with "admin" is an admin.
    await _tokenManager.saveTokens(_demoTokens);
    return _saveUser(
      UserData(
        id: '1',
        name: email.split('@').first,
        email: email,
        role: email.startsWith('admin') ? UserRole.admin : UserRole.user,
      ),
    );
  }

  Future<UserData> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    // TODO: the signup API, like login (ApiEndpoints.signup).
    await _tokenManager.saveTokens(_demoTokens);
    return _saveUser(UserData(id: '1', name: name, email: email));
  }

  Future<void> logout() async {
    // TODO: tell the API (ApiEndpoints.logout) before clearing.
    await clearSession();
  }

  /// Forgets the user and the tokens. Used on logout and when the server
  /// ends the session (a 401 the token strategy cannot fix).
  Future<void> clearSession() async {
    await _tokenManager.clear();
    await CacheHelper.removeUserData();
  }

  Future<UserData> _saveUser(UserData user) async {
    await CacheHelper.setUserData(jsonEncode(user.toJson()));
    return user;
  }

  /// Stands in for the login response until the API exists.
  static const AuthTokens _demoTokens = AuthTokens(
    accessToken: 'demo-access-token',
    refreshToken: 'demo-refresh-token',
  );
}
