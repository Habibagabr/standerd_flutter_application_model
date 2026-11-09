import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:standerd_flutter_application_model/core/cubits/connectivity_cubit/connectivity_cubit.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';

/// Internet on or off at will, counting the checks.
class FakeInternetChecker implements InternetChecker {
  FakeInternetChecker({this.online = true});

  bool online;
  int calls = 0;

  @override
  Future<bool> hasInternet() async {
    calls++;
    return online;
  }
}

/// Wi-Fi / data switched on or off, as connectivity_plus reports it.
class FakeNetwork {
  final StreamController<List<ConnectivityResult>> _changes =
      StreamController<List<ConnectivityResult>>.broadcast();

  Stream<List<ConnectivityResult>> get changes => _changes.stream;

  void wifi() => _changes.add([ConnectivityResult.wifi]);
  void none() => _changes.add([ConnectivityResult.none]);
}

/// Puts a [ConnectivityCubit] on fakes into getIt, in place of the real
/// one (which needs the platform plugin and real HTTP).
FakeInternetChecker useFakeConnectivity({
  bool online = true,
  FakeNetwork? network,
}) {
  final FakeInternetChecker checker = FakeInternetChecker(online: online);
  getIt.unregister<ConnectivityCubit>();
  getIt.registerLazySingleton<ConnectivityCubit>(
    () => ConnectivityCubit(
      checker: checker,
      networkChanges: (network ?? FakeNetwork()).changes,
    ),
    dispose: (cubit) => cubit.close(),
  );
  return checker;
}
