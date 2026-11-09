/// The permissions the capability packages can ask for.
enum AppPermission {
  camera,

  /// Location while the app is open.
  location,

  /// Location at all times, also when the app is closed ("Allow all the
  /// time"). Android only asks for it after [location] is granted.
  locationAlways,

  /// Showing notifications (Android 13+), e.g. the tracking notification.
  notification,
}

/// What the user decided.
enum PermissionResult {
  granted,

  /// Not granted yet; asking again shows the system prompt.
  denied,

  /// The system will not ask again: only the app settings can change it.
  permanentlyDenied,
}
