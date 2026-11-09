import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/connectivity_cubit/connectivity_cubit.dart';
import '../extensions/app_themes_extension.dart';
import '../extensions/localization_extension.dart';
import '../theme/colors/app_palette.dart';
import '../theme/dimens/dimens.dart';
import '../theme/text/text.dart';

/// Wraps the whole app (MaterialApp.builder): while there is no internet a
/// "No internet connection" bar sits at the top of every screen, dialog
/// and sheet, and it goes away by itself once the internet is back.
///
/// Watches only while the app is on screen, to save battery.
class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({super.key, required this.child});

  final Widget child;

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  late final ConnectivityCubit _cubit = context.read<ConnectivityCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _cubit.start();
    _lifecycle = AppLifecycleListener(
      onShow: _cubit.start,
      onHide: _cubit.stop,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _cubit.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, InternetStatus>(
      builder: (context, status) {
        final bool offline = status == InternetStatus.disconnected;
        return Column(
          children: [
            offline ? const OfflineBar() : const SizedBox.shrink(),
            Expanded(
              // The bar already covers the status bar area.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: offline,
                child: widget.child,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The red "No internet connection" bar.
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Material(
        color: context.appColors.error,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: padding(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: AppSizes.iconSm,
                  color: AppPalette.white,
                ),
                AppGaps.horizontalSm,
                Flexible(
                  child: Text(
                    context.tr.networkErrorTitle,
                    style: AppTextStyles.bodySmall(
                      color: AppPalette.white,
                      weight: AppFontWeights.semiBold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
