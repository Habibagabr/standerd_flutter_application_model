import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/main_app_cubit/main_app_cubit.dart';
import '../../../../core/cubits/main_app_cubit/main_app_state.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/app_segmented_tile_btn.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../biometric/ui/biometric_setting_tile.dart';
import '../widgets/capabilities_demo.dart';
import '../widgets/core_widgets_demo.dart';
import '../widgets/user_header.dart';
import '../widgets/paginated_list_demo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MainAppCubit cubit = context.read<MainAppCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr.home)),
      body: ListView(
        padding: screenPadding(),
        children: [
          const UserHeader(),
          AppGaps.verticalLg,
          BlocBuilder<MainAppCubit, MainAppState>(
            builder: (context, state) => Column(
              children: [
                AppSwitch(
                  title: context.tr.darkMode,
                  value: state.isDarkMode,
                  onChanged: cubit.setDarkMode,
                ),
                AppGaps.verticalSm,
                AppSegmentedTileBtn(
                  title: Text(context.tr.language),
                  value: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                  ],
                  onChanged: (String value) {
                    cubit.changeLanguage(value);
                  },
                  selected: state.languageCode,
                ),
              ],
            ),
          ),
          AppGaps.verticalSm,
          const BiometricSettingTile(),
          AppGaps.verticalLg,
          const CapabilitiesDemo(),
          AppGaps.verticalLg,
          const CoreWidgetsDemo(),
          AppGaps.verticalLg,
          const PaginatedListDemo(),
          AppGaps.verticalLg,
          OutlinedButton.icon(
            onPressed: () => context.read<AuthCubit>().logout(),
            icon: const Icon(Icons.logout_rounded),
            label: Text(context.tr.logout),
          ),
        ],
      ),
    );
  }
}
