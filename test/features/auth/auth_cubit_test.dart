import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_contact.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_state.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/user_data.dart';
import 'package:standerd_flutter_application_model/features/auth/data/repository/auth_repository.dart';

import '../../helpers/test_users.dart';

/// A repository whose login fails the way Dio reports a 401 from the API.
class FailingAuthRepository extends AuthRepository {
  FailingAuthRepository({required super.tokenManager});

  @override
  Future<ApiResult<UserData>> login({
    required AuthContact contact,
    required String password,
    required CancelToken cancelToken,
  }) => ApiResult.guard(() {
    final request = RequestOptions(path: '/login');
    throw DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: request, statusCode: 401),
    );
  });
}

Future<void> setUpWith(Map<String, Object> saved) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(saved);
  await getIt.reset();
  await setupDependencies();
}

void main() {
  test('getIt gives the same AuthCubit everywhere', () async {
    await setUpWith({});
    expect(identical(getIt<AuthCubit>(), getIt<AuthCubit>()), true);
  });

  test('Starts logged out when nothing is saved', () async {
    await setUpWith({});
    expect(getIt<AuthCubit>().state, isA<Unauthenticated>());
  });

  test('Starts logged in when the flag was saved', () async {
    await setUpWith({CacheKeys.userData: savedUser});
    expect(getIt<AuthCubit>().state, isA<Authenticated>());
  });

  test('login: loading, then logged in and saved', () async {
    await setUpWith({});
    final cubit = getIt<AuthCubit>();
    final states = <Object>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.login(identifier: ' user@hts.com ', password: 'secret123');
    await pumpEventQueue();
    await sub.cancel();

    expect(states, [isA<AuthLoading>(), isA<Authenticated>()]);
    expect(CacheHelper.getUserData(), isNotNull);
  });

  test('logout: loading, then logged out and saved', () async {
    await setUpWith({CacheKeys.userData: savedUser});
    final cubit = getIt<AuthCubit>();
    final states = <Object>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.logout();
    await pumpEventQueue();
    await sub.cancel();

    expect(states, [isA<AuthLoading>(), isA<Unauthenticated>()]);
    expect(CacheHelper.getUserData(), isNull);
  });

  test(
    'A failed login gives AuthFailure with the translated message',
    () async {
      await setUpWith({});
      getIt.unregister<AuthCubit>();
      getIt.registerLazySingleton<AuthCubit>(
        () => AuthCubit(FailingAuthRepository(tokenManager: getIt())),
      );
      final cubit = getIt<AuthCubit>();

      await cubit.login(identifier: 'user@hts.com', password: 'wrong');

      final state = cubit.state;
      expect(state, isA<AuthFailure>());
      expect((state as AuthFailure).message, 'Wrong email or password.');
      expect(cubit.isLoggedIn, false);
      expect(CacheHelper.getUserData(), isNull);
    },
  );

  test('States compare by value (freezed)', () {
    expect(const AuthFailure('x'), const AuthState.failure('x'));
    expect(const AuthFailure('x'), isNot(const AuthFailure('y')));
    expect(
      const Authenticated(testUser),
      const AuthState.authenticated(testUser),
    );
    expect(
      const Authenticated(testUser),
      isNot(const Authenticated(testAdmin)),
    );
    expect(const AuthFailure('x').toString(), contains('x'));
  });

  group('User data in the cache', () {
    test('Starts logged in as the saved user, with the same role', () async {
      await setUpWith({CacheKeys.userData: savedAdmin});
      expect(getIt<AuthCubit>().state, const Authenticated(testAdmin));
      expect(getIt<AuthCubit>().user?.isAdmin, true);
    });

    test('Login saves the user, and a restart reads it back', () async {
      await setUpWith({});
      await getIt<AuthCubit>().login(
        identifier: 'admin@hts.com',
        password: 'secret123',
      );
      final UserData? loggedIn = getIt<AuthCubit>().user;
      expect(loggedIn?.role, UserRole.admin);

      // Restart: a fresh cubit built from what is on disk.
      final restarted = AuthCubit(AuthRepository(tokenManager: getIt()));
      expect(restarted.user, loggedIn);
    });

    test('Logout removes the saved user', () async {
      await setUpWith({CacheKeys.userData: savedUser});
      await getIt<AuthCubit>().logout();
      expect(CacheHelper.getUserData(), isNull);
      expect(AuthCubit(AuthRepository(tokenManager: getIt())).user, isNull);
    });

    test('A broken saved user means logged out, and it is cleared', () async {
      await setUpWith({CacheKeys.userData: '{"not": "a user"}'});
      expect(getIt<AuthCubit>().state, const Unauthenticated());
      await pumpEventQueue();
      expect(CacheHelper.getUserData(), isNull);
    });
  });

  group('UserData from the API', () {
    test('reads the usual fields', () {
      final user = UserData.fromJson({
        'id': 12,
        'name': 'Sara',
        'email': 'sara@hts.com',
        'role': 'manager',
        'phone': '0100',
        'avatar_url': 'https://x/y.png',
      });
      expect(user.id, '12');
      expect(user.role, UserRole.manager);
      expect(user.isManager, true);
      expect(user.avatarUrl, 'https://x/y.png');
    });

    test('an unknown role does not crash; a missing role is user', () {
      final base = {'id': '1', 'name': 'A', 'email': 'a@b.c'};
      expect(
        UserData.fromJson({...base, 'role': 'super_admin'}).role,
        UserRole.unknown,
      );
      expect(UserData.fromJson(base).role, UserRole.user);
    });

    test('toJson → fromJson gives the same user', () {
      expect(UserData.fromJson(testAdmin.toJson()), testAdmin);
    });

    test('hasAnyRole', () {
      expect(testAdmin.hasAnyRole({UserRole.admin, UserRole.manager}), true);
      expect(testUser.hasAnyRole({UserRole.admin, UserRole.manager}), false);
    });
  });

  group('Tokens and session expiry', () {
    test('Login saves the tokens, logout clears them', () async {
      await setUpWith({});
      final TokenStorage storage = getIt();
      await getIt<AuthCubit>().login(
        identifier: 'user@hts.com',
        password: 'secret123',
      );
      expect(await storage.readAccessToken(), isNotNull);

      await getIt<AuthCubit>().logout();
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });

    test('sessionExpired logs out once and forgets the user', () async {
      await setUpWith({CacheKeys.userData: savedUser});
      final cubit = getIt<AuthCubit>();
      final states = <Object>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.sessionExpired();
      await cubit.sessionExpired();
      await pumpEventQueue();
      await sub.cancel();

      expect(states, [const Unauthenticated()]);
      expect(CacheHelper.getUserData(), isNull);
    });

    test('getIt builds the manager the config asks for', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      await getIt.reset();
      await setupDependencies(
        env: EnvConfig.fromValues(
          environment: 'dev',
          baseUrl: 'https://api.test',
          tokenStrategy: 'single',
        ),
      );
      expect(getIt<TokenManager>(), isA<SingleTokenManager>());
      expect(getIt<Dio>().options.baseUrl, 'https://api.test');
      expect(
        getIt<Dio>().interceptors.whereType<AuthInterceptor>(),
        hasLength(1),
      );
    });
  });
}
