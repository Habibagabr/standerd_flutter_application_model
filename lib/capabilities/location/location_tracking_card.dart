import 'package:app_location/app_location.dart';
import 'package:app_permissions/app_permissions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/app_themes_extension.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/permissions/permission_flow.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_dialog.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import 'location_tracking_cubit.dart';

/// A card with the tracking switch, its state and the last location.
class LocationTrackingCard extends StatelessWidget {
  const LocationTrackingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationTrackingCubit, LocationTrackingState>(
      bloc: getIt<LocationTrackingCubit>(),
      builder: (context, state) {
        final AppThemeColors colors = context.appColors;
        final Position? last = state.lastPosition;
        return Card(
          child: SwitchListTile(
            secondary: Icon(
              state.isRunning
                  ? Icons.location_on_rounded
                  : Icons.location_off_rounded,
              color: state.isRunning ? colors.success : colors.iconColor,
            ),
            title: Text(context.tr.locationTracking),
            subtitle: Text(
              [
                state.isRunning
                    ? context.tr.trackingOn
                    : context.tr.trackingOff,
                if (state.isRunning && last != null)
                  context.tr.lastLocation(
                    last.latitude.toStringAsFixed(5),
                    last.longitude.toStringAsFixed(5),
                  ),
              ].join('\n'),
            ),
            value: state.isRunning,
            onChanged: state.isBusy
                ? null
                : (on) => on
                      ? startTrackingFlow(context)
                      : getIt<LocationTrackingCubit>().stop(),
          ),
        );
      },
    );
  }
}

/// Everything tracking needs, asked in order with a reason for each, then
/// starts it. Returns whether tracking runs.
Future<bool> startTrackingFlow(BuildContext context) async {
  final LocationTracker tracker = getIt<LocationTracker>();

  // 1. GPS switched on.
  if (!await tracker.isLocationServiceEnabled) {
    if (!context.mounted) return false;
    final bool open = await showAppDialog(
      context: context,
      icon: Icons.location_off_rounded,
      title: context.tr.locationServiceOffTitle,
      body: Text(context.tr.locationServiceOffBody),
      okText: context.tr.openSettings,
      cancelText: context.tr.notNow,
    );
    if (open) await tracker.openLocationSettings();
    return false;
  }

  // 2. Location, then "all the time" (needed to restart after a reboot).
  if (!context.mounted) return false;
  if (!await ensurePermission(
    context,
    AppPermission.location,
    reason: context.tr.locationPermissionReason,
  )) {
    return false;
  }
  if (!context.mounted) return false;
  if (!await ensurePermission(
    context,
    AppPermission.locationAlways,
    reason: context.tr.backgroundLocationPermissionReason,
  )) {
    return false;
  }

  // 3. The notification (Android 13+). Tracking works without it, it is
  //    just hidden, so a refusal does not stop here.
  if (!context.mounted) return false;
  await ensurePermission(
    context,
    AppPermission.notification,
    reason: context.tr.notificationPermissionReason,
  );

  // 4. No battery restrictions, or some phones stop the service.
  if (!await tracker.isIgnoringBatteryOptimizations) {
    if (!context.mounted) return false;
    final bool allow = await showAppDialog(
      context: context,
      icon: Icons.battery_alert_rounded,
      title: context.tr.permissionNeededTitle,
      body: Text(context.tr.batteryOptimizationReason),
      okText: context.tr.permissionContinue,
      cancelText: context.tr.notNow,
    );
    if (allow) await tracker.requestIgnoreBatteryOptimization();
  }

  if (!context.mounted) return false;
  try {
    await getIt<LocationTrackingCubit>().start(
      notificationTitle: context.tr.trackingNotificationTitle,
      notificationText: context.tr.trackingNotificationText,
    );
    return true;
  } catch (_) {
    if (context.mounted) {
      context.showErrorSnackBar(context.tr.trackingStartFailed);
    }
    return false;
  }
}
