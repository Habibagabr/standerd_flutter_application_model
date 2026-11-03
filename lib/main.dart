import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

import 'capabilities/capabilities.dart';
import 'core/cubits/connectivity_cubit/connectivity_cubit.dart';
import 'core/cubits/main_app_cubit/main_app_cubit.dart';
import 'core/cubits/main_app_cubit/main_app_state.dart';
import 'core/di/injection.dart';
import 'core/error/reporting/error_reporter.dart';
import 'core/error/reporting/global_error_handler.dart';
import 'core/firebase/app_firebase_service.dart';
import 'core/routes/app_routers.dart';
import 'core/widgets/connectivity_banner.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/ui/widgets/auth_navigation_listener.dart';
import 'l10n/app_localizations.dart';

void main() {
  final AppErrorReporter errorReporter = AppErrorReporter();
  // Everything runs inside the guarded zone, so no error goes unreported:
  // framework errors, platform errors, async gaps and isolate errors.
  GlobalErrorHandler(errorReporter).runGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await setupDependencies(errorReporter: errorReporter);
    // Does nothing when config/<env>.json has firebaseEnabled: false.
    await getIt<AppFirebaseService>().initialize();
    _reportLoggedInUser(errorReporter);
    runApp(const MyApp());
  });
}

/// Ties error reports to the logged-in user's id (never their email).
void _reportLoggedInUser(ErrorReporter reporter) {
  final AuthCubit auth = getIt<AuthCubit>();
  reporter.setUserId(auth.user?.id);
  auth.stream.listen((_) => reporter.setUserId(auth.user?.id));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The cubits live in getIt for the whole app run; .value only shares
    // them with the widget tree (it does not close them).
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<MainAppCubit>()),
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider.value(value: getIt<ConnectivityCubit>()),
      ],
      child: BlocBuilder<MainAppCubit, MainAppState>(
        // Hosts the app's snack bars (toastification) above every screen.
        builder: (context, state) => ToastificationWrapper(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: AppRouter.navigatorKey,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: state.theme,
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: AppRouter.initialRoute,
            onGenerateInitialRoutes: AppRouter.onGenerateInitialRoutes,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) => wrapWithCapabilities(
              context,
              ConnectivityBanner(child: AuthNavigationListener(child: child!)),
            ),
          ),
        ),
      ),
    );
  }
}
