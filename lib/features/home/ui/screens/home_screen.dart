import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/main_app_cubit/main_app_cubit.dart';
import '../../../../core/cubits/main_app_cubit/main_app_state.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/data/auth_session.dart';
import '../widgets/core_widgets_demo.dart';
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
          BlocBuilder<MainAppCubit, MainAppState>(
            builder: (context, state) => Column(
              children: [
                SwitchListTile(
                  title: Text(context.tr.darkMode),
                  value: state.isDarkMode,
                  onChanged: cubit.setDarkMode,
                ),
                AppGaps.verticalSm,
                ListTile(
                  title: Text(context.tr.language),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                    ],
                    selected: {state.languageCode},
                    onSelectionChanged: (codes) =>
                        cubit.changeLanguage(codes.first),
                  ),
                ),
              ],
            ),
          ),
          AppGaps.verticalLg,
          const CoreWidgetsDemo(),
          AppGaps.verticalLg,
          const PaginatedListDemo(),
          AppGaps.verticalLg,
          OutlinedButton.icon(
            onPressed: () => AuthSession.logOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: Text(context.tr.logout),
          ),
        ],
      ),
    );
  }
}
