# Showcase

The app's home screen for now: **one bar per module of the project** (the same
33 as `docs/Project_Modules.xlsx`). Tapping a bar opens it in place with every
feature of that module, calling the real code the app uses: the real
`LocationTracker`, `CameraCapture`, `ApiClient`, cubits, screens and widgets.
Nothing here re-implements a module.

A plain `flutter run` opens it:

```bash
flutter run --dart-define-from-file=config/dev.json
```

## Remove it (new project from the template)

1. Delete `lib/showcase/` and `test/showcase/`.
2. In `lib/main.dart`, delete the two lines marked `// SHOWCASE`:
   ```dart
   import 'showcase/showcase.dart'; // SHOWCASE
   installShowcase(); // SHOWCASE
   ```

The normal home screen (`lib/features/home`) opens again, and no other file
refers to the showcase. Dart has no way to leave a missing import, so those
two lines are the only link.

## Files

| File | What it does |
| --- | --- |
| `showcase.dart` | `installShowcase()`: makes the showcase the home (through `AppRouter.screenOverrides`) |
| `showcase_home.dart` | The home: groups, search, one `ModuleBar` per module |
| `showcase_modules.dart` | The list of modules: number, name, group, summary, features |
| `demos/*.dart` | The features of each module, grouped like the home |
| `demo_server.dart` | A fake API server, so network features work without a backend |
| `demo_kit.dart` | Small widgets the features share |

Tests: `test/showcase/showcase_test.dart` (each bar opens without an error,
API results, request cancellation, normal home without the showcase).

Features that need the network: SSL pinning (6) and images (22). Features
that need a phone: permissions, camera, location, uploads, biometrics.
