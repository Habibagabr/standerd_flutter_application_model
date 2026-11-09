import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../config/firebase_config.dart';
import '../app_firebase_service.dart';
import '../firebase_module.dart';

/// Runs in its own isolate when a message arrives while the app is in the
/// background or closed. Must stay a top-level function.
///
/// Notification messages are shown by the system without it; put work for
/// data-only messages here (it cannot touch the app's widgets or getIt).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: AppFirebaseService.optionsFor(FirebaseConfig.fromEnvironment()),
  );
}

/// Firebase Cloud Messaging: permission, this device's registration id,
/// and the messages, as streams the app can listen to.
///
/// ```dart
/// final push = getIt<AppFirebaseService>().module<PushNotificationsModule>();
/// push?.onMessageOpened.listen((message) => openScreenFor(message.data));
/// ```
class PushNotificationsModule implements FirebaseModule {
  PushNotificationsModule({
    this.requestPermissionOnStart = true,
    this.onRegistered,
    this.onUnregistered,
    FirebaseMessaging Function()? messaging,
  }) : _messagingFactory = messaging ?? (() => FirebaseMessaging.instance);

  /// False to ask later instead (call [requestPermission] at a better
  /// moment, e.g. after onboarding).
  final bool requestPermissionOnStart;

  /// Called with this device's id on start and whenever it changes: send it
  /// to your server, which pushes to the device with it.
  final Future<void> Function(String registrationId)? onRegistered;

  /// Called with an id that no longer receives pushes: remove it from your
  /// server.
  final Future<void> Function(String registrationId)? onUnregistered;

  final FirebaseMessaging Function() _messagingFactory;

  // Only reachable after Firebase.initializeApp.
  late final FirebaseMessaging _messaging = _messagingFactory();

  final StreamController<RemoteMessage> _foreground =
      StreamController<RemoteMessage>.broadcast();
  final StreamController<RemoteMessage> _opened =
      StreamController<RemoteMessage>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];

  String? _registrationId;
  RemoteMessage? _initialMessage;

  /// This device's id for direct pushes (the Firebase Installation ID),
  /// once registered.
  String? get registrationId => _registrationId;

  /// The notification the user tapped to open the app from closed, if any.
  RemoteMessage? get initialMessage => _initialMessage;

  /// Messages received while the app is open (the system does not show
  /// these on Android: show them in the app, e.g. with AppSnackBar).
  Stream<RemoteMessage> get onForegroundMessage => _foreground.stream;

  /// Notifications the user tapped while the app was in the background.
  Stream<RemoteMessage> get onMessageOpened => _opened.stream;

  @override
  String get name => 'pushNotifications';

  @override
  bool isEnabled(FirebaseConfig config) => config.pushNotificationsEnabled;

  @override
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_foreground.add))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_opened.add))
      ..add(_messaging.onRegistered.listen(_registered))
      ..add(_messaging.onUnregistered.listen(_unregistered));

    if (requestPermissionOnStart) await requestPermission();
    // iOS: show notifications while the app is open too.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    _initialMessage = await _messaging.getInitialMessage();
    // The id arrives on onRegistered.
    await _messaging.register();
  }

  /// Asks the user (Android 13+ and iOS). True when notifications are
  /// allowed.
  Future<bool> requestPermission() async {
    final NotificationSettings settings = await _messaging.requestPermission();
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => true,
      _ => false,
    };
  }

  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  /// Stops pushes to this device (e.g. on logout). Call [register] to get
  /// them again.
  Future<void> unregister() => _messaging.unregister();

  Future<void> register() => _messaging.register();

  Future<void> _registered(String id) async {
    if (id == _registrationId) return;
    _registrationId = id;
    await onRegistered?.call(id);
  }

  Future<void> _unregistered(String id) async {
    if (id == _registrationId) _registrationId = null;
    await onUnregistered?.call(id);
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _foreground.close();
    await _opened.close();
  }
}
