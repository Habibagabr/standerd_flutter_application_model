# app_location (Android only)

Background location tracking that keeps sending the location to the server
while the app is closed, removed from recent apps, after a reboot and after
an app update. Free: flutter_foreground_task + geolocator.

- `LocationTracker`: start / stop the foreground service, battery
  optimisation, GPS switched off.
- `LocationTaskHandler`: runs in the service; buffers points (saved, so a
  restart loses nothing) and sends them in batches every 30 s.

## Turn it on in an app
1. `pubspec.yaml`: `app_location: {path: packages/app_location}`.
   The location, background location and foreground service permissions
   are added to the Android app automatically.
2. Keep `lib/capabilities/location/` and its
   `registerLocationCapability()` line in `lib/capabilities/capabilities.dart`.
3. Google Play: background location needs the **Location permissions
   declaration** in Play Console (with a short video of the feature), and
   the foreground service needs the **Foreground service declaration**.

## Turn it off
Remove the dependency, delete `lib/capabilities/location/` and the
`registerLocationCapability()` line. All the permissions disappear.

## Known limits
- Some brands kill background services anyway; the user has to allow
  "no battery restrictions" / "auto start". See https://dontkillmyapp.com.
- If the user force-stops the app in system settings, Android stops
  everything until the app is opened again.
