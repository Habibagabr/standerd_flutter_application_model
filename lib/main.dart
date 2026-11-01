import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

import 'core/cache/cache_helper.dart';
import 'core/cubits/main_app_cubit/main_app_cubit.dart';
import 'core/cubits/main_app_cubit/main_app_state.dart';
import 'core/routes/app_routers.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MainAppCubit(),
      child: BlocBuilder<MainAppCubit, MainAppState>(
        // Hosts the app's snack bars (toastification) above every screen.
        builder: (context, state) => ToastificationWrapper(
          child: MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: state.theme,
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: AppRouter.initialRoute,
            onGenerateInitialRoutes: AppRouter.onGenerateInitialRoutes,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
