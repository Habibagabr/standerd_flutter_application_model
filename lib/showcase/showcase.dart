// SHOWCASE — a home screen that tries every module of the project.
//
// To start a new project from the template, remove the showcase:
//   1. delete lib/showcase/ and test/showcase/
//   2. delete the two lines marked `// SHOWCASE` in lib/main.dart
// The normal home screen (features/home) then opens again.

import '../core/routes/app_routers.dart';
import '../core/routes/app_routes.dart';
import 'showcase_home.dart';

/// Makes the showcase the app's home. Called once from `main()`.
void installShowcase() {
  AppRouter.screenOverrides[AppRoutes.home] = (_) => const ShowcaseHome();
}
