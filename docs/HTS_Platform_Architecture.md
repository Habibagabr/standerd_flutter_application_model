# HTS Platform Architecture
## Centralized Flutter Package Management & Multi-Application Release Ecosystem

| | |
|---|---|
| **Document type** | Technical architecture & implementation blueprint |
| **Audience** | Flutter developers, DevOps engineers, backend engineers, technical management |
| **Status** | Proposal for review: recommendations are marked; open decisions are listed in §20 |
| **Baseline** | The existing HTS Standard Model app (Flutter 3.47 / Dart 3.13) with 33 completed modules |
| **Prices checked on** | 2026-11-08 (see §16; prices change, re-check before purchase) |

**How to read the markers used throughout this document**

| Marker | Meaning |
|---|---|
| **[REQUIRED]** | Confirmed requirement from HTS, or a technical necessity without which the system does not work. |
| **[RECOMMENDED]** | The author's recommendation. HTS may choose differently; trade-offs are given. |
| **[OPTIONAL]** | Useful, but the system works without it. Can be added later. |
| **[ASSUMPTION]** | Something assumed because it was not specified. Validate it. |
| **[DECISION]** | An unresolved decision HTS must make (collected in §20). |
| **[CORRECTION]** | A place where an assumption in the original brief is technically inaccurate or incomplete, with the correction. |

---

## 1. Executive Summary

HTS wants every new Flutter application to be assembled from a shared, versioned set of building blocks (authentication, networking, camera, location, upload, …) instead of re-implementing them, and wants a fix in one building block to reach every application that uses it, quickly and safely.

The architecture proposed here has **six parts**, each with one job:

| # | Component | Its one job | Built or bought |
|---|---|---|---|
| 1 | **Standard Model monorepo** (`hts_standard_model`, GitHub + Melos) | Source code, tests and release process of all shared `hts_*` packages | Built by HTS on existing tools |
| 2 | **Private package registry** (Cloudsmith) | Stores every published package version; apps download them from here at build time | Bought (SaaS) |
| 3 | **Application repositories** (`app_a`, `app_b`, …) | Each app picks the packages it needs, pins exact versions in `pubspec.lock`, builds and ships itself | Built by HTS |
| 4 | **Central Apps Registry** (`hts_apps_registry`) | Knows which apps exist, which packages each *released* build contains, and where each app is distributed | Built by HTS (Git-based first, database later if needed) |
| 5 | **Dependency update automation** (Renovate + a small HTS fan-out workflow) | When a package is released, opens update Pull Requests (PRs) only in the apps that use it | Mostly configured, a little built |
| 6 | **Update Policy Service + in-app update check** (`hts_update` package + policy files on a CDN) | Tells an installed app, at start-up, whether its build is still allowed, recommended to update, or must update | Built by HTS (small) |

**The constraint that shapes everything [REQUIRED]:** publishing `hts_auth 1.2.1` changes nothing on any phone. Each app that wants the fix must resolve the new version, rebuild its binary (AAB/APK/IPA), and release it through its store or distribution server. Only *after* that release is actually available to users may HTS raise the minimum supported build so that older installs are forced to update. The whole pipeline is designed around this order:

```text
package fix → package release → app update PRs → app CI → merge → app build → store/server release
→ release recorded in registry → (only now) update policy raised → users forced/asked to update
```

**Key recommendations**

1. **[RECOMMENDED]** Melos 8 on top of Dart *pub workspaces*, independent package versions, Conventional Commits, and a **Release PR** model (versions and changelogs are proposed in a PR, reviewed, merged, then tagged and published by a separate workflow). PR validation never changes versions.
2. **[RECOMMENDED]** Cloudsmith as the private Dart registry, one production repository, prerelease versions (`1.3.0-dev.1`) for testing instead of separate registries at the start.
3. **[RECOMMENDED]** Use **Renovate** (free, supports Dart `pub`, private hosted registries, grouping, automerge rules) for the update PRs, triggered immediately by a package release, instead of writing a PR bot from scratch. HTS writes only the "who is affected" fan-out step.
4. **[RECOMMENDED]** Central Apps Registry as a **Git repository of YAML/JSON records** (static app metadata written by humans, release records written by app CD), with a generated index. Move to PostgreSQL only when the trigger conditions in §8.6 are met. This is a refinement of HTS's hybrid preference: scanning repositories is used to *bootstrap and reconcile*, never as the source of truth for what is released.
5. **[RECOMMENDED]** The runtime policy is expressed in **app build numbers**, not package versions. When a package version is unsafe, tooling translates "`hts_auth` < 1.2.1 is unsafe" into "for `app_a`, minimum build is 57" using the registry, and only after build 57 is fully rolled out. The backend also enforces it (HTTP 426) so that a modified or offline-cached client cannot bypass it.
6. **[RECOMMENDED]** Google Play for public apps. For internal/enterprise apps, prefer **Managed Google Play private apps** over a self-built APK server; build the HTS Distribution Server only if devices cannot use Google Play at all.

**Minimum viable setup cost:** see §16.6. In short, HTS can start with GitHub Team, a low Cloudsmith tier, the one-time Google Play fee, and free tiers for everything else, without locking itself into choices that are expensive to undo.

---

## 2. Business Requirements & Goals

### 2.1 Confirmed requirements [REQUIRED]

| ID | Requirement |
|---|---|
| BR-1 | Shared functionality lives once, as independently versioned Flutter packages (`hts_core`, `hts_auth`, `hts_net`, `hts_camera`, `hts_location`, `hts_upload`, and future ones). |
| BR-2 | Each application selects only the packages it needs (App C may have no authentication at all). |
| BR-3 | HTS can grow to 10, 20 or more applications without duplicating work. |
| BR-4 | When a package is released, HTS can identify every application that depends on it. |
| BR-5 | Dependency-update PRs are created automatically in the affected application repositories only. |
| BR-6 | Each affected application validates the update in its own CI. |
| BR-7 | Approved updates are merged and produce new application releases. |
| BR-8 | Releases are distributed via Google Play or HTS private distribution. |
| BR-9 | HTS can enforce update policies (recommended or mandatory) on installed applications. |

### 2.2 Goals (quality attributes)

| Goal | Measured by |
|---|---|
| **Safety** | No user is ever blocked by a forced update that they cannot install (§13.6). No unreviewed code reaches production. |
| **Speed for fixes** | A critical package fix can reach production builds of all affected apps within one working day, given green CI. |
| **Low duplication** | A new app starts with zero copy-pasted platform code. |
| **Traceability** | For any installed build HTS can say exactly which package versions it contains (App Manifest, §12). |
| **Low running cost** | Free tiers and small plans until scale requires more (§16). |
| **Independence** | One app's broken CI never blocks a package release or another app's release. |

### 2.3 Non-goals

- Updating code inside already-installed apps without a new binary. (Code push tools such as Shorebird exist; they are discussed as an optional add-on in §13.9 and are not part of the core design.)
- Sharing one binary across apps. Each app remains its own product with its own application ID, signing key and release cadence.

### 2.4 Corrections to the original brief

| # | Brief said / implied | Correction |
|---|---|---|
| C-1 | "All the phones that install the 3 APKs will force update" when the package updates. | **[CORRECTION]** Phones can only be *asked* or *forced* to install a newer build that already exists in the store. The force only applies after each app has been rebuilt and released. Forcing earlier blocks users with nothing to install. |
| C-2 | `flutter pub upgrade hts_auth` gets the new version. | **[CORRECTION]** It upgrades to the newest version *allowed by the constraint in `pubspec.yaml`*. If the app says `hts_auth: ^1.2.0` and the release is `2.0.0`, nothing changes. A major version needs a constraint change (`dart pub add "hts_auth@{hosted: <registry url>, version: ^2.0.0}"` or `dart pub upgrade --major-versions hts_auth`). The automation must check the resolved version in `pubspec.lock` afterwards, not assume it. |
| C-3 | Cloudsmith "manages" applications. | **[CORRECTION]** Cloudsmith only stores packages. It does not know which apps use a package (pub does not report consumers to the registry) and it does not distribute APKs in this design. |
| C-4 | The app compares package versions with the registry at start-up. | **[CORRECTION]** The app never contacts Cloudsmith or the Apps Registry at runtime. It sends its own build identity to the Update Policy Service; the policy is expressed in app builds (§13). |
| C-5 | Commit messages decide versions. | **[CORRECTION]** Conventional Commits *propose* a version bump. A human reviews it in the Release PR, and an API-diff tool (§10.6) checks for undeclared breaking changes. |
| C-6 | A custom service must create the update PRs. | **[CORRECTION/IMPROVEMENT]** Existing tools (Renovate, or Dependabot) already create pub dependency PRs against private registries. HTS only needs a small trigger. |

---

## 3. Architecture Overview

### 3.1 The big picture in one paragraph

Developers change shared code in **one** repository (`hts_standard_model`). After review, a release workflow publishes new package versions to **Cloudsmith** and emits a "package released" event. A fan-out workflow looks up the **Central Apps Registry** to find which application repositories use that package and triggers **Renovate** in exactly those repositories. Renovate opens an update PR in each one. Each app's **own CI** validates it; after approval and merge, the app's **release CD** generates an **App Manifest** from `pubspec.lock`, builds and signs the binary, ships it to **Google Play** (or the HTS distribution channel), and writes a **release record** back to the registry. When the rollout is complete, a release manager (or an automated, approved step) raises the **Update Policy** for that app. On each start, the installed app sends its build number to the **Update Policy Service** and continues, recommends an update, or blocks with a force-update screen.

### 3.2 Logical layers

```text
┌────────────────────────────────────────────────────────────────────────────┐
│  BUILD-TIME WORLD (developers, CI, registries)                             │
│                                                                            │
│  hts_standard_model ──publish──► Cloudsmith ◄──pub get── app repos         │
│        │ release event                                    │   ▲            │
│        ▼                                                  │   │ update PRs │
│  fan-out workflow ──query──► Central Apps Registry ◄──────┘   │            │
│        └──────────trigger─────────► Renovate ─────────────────┘            │
│                                                                            │
│  app release CD ──upload──► Google Play / HTS distribution                 │
│        └──release record──► Central Apps Registry                          │
├────────────────────────────────────────────────────────────────────────────┤
│  RUN-TIME WORLD (phones, backend)                                          │
│                                                                            │
│  Installed app (embedded App Manifest) ──GET policy──► Update Policy Svc   │
│  Installed app ──API calls with X-App-Build──► HTS backend (426 if too old)│
│  Installed app ──open store / download──► Google Play / HTS distribution   │
└────────────────────────────────────────────────────────────────────────────┘
```

The two worlds share **no** runtime connection: phones never talk to GitHub, Cloudsmith or the Apps Registry. The only bridge is people and tooling: the policy is *derived* from registry data and *published* to the Update Policy Service.

---

## 4. System Components & Responsibilities

### 4.1 Responsibility matrix

| Component | Owns (source of truth for) | Does **not** own | Talks to |
|---|---|---|---|
| `hts_standard_model` repo | Package source, tests, changelogs, versions, release tags | Which apps use a package | GitHub Actions, Cloudsmith (publish) |
| Platform CI (PR) | Validation of package changes | Versions, publishing | GitHub |
| Platform Release CD | Tagging and publishing approved versions; emitting release events | Updating apps | Cloudsmith, fan-out workflow |
| Cloudsmith | Immutable published package artifacts | Consumers, apps, APKs | CI (publish), developers/CI (download) |
| App repositories | App code, chosen packages, constraints (`pubspec.yaml`), resolved versions (`pubspec.lock`) | Other apps | Cloudsmith (pub get), GitHub Actions |
| App CI (PR) | Validation of an app change, incl. update PRs | Releasing | GitHub |
| App Release CD | Building, signing, uploading, recording a release | Policy decisions | Play Console / HTS distribution, Apps Registry |
| Central Apps Registry | App metadata, distribution channels, **released** dependency sets, lifecycle state | Runtime policy, package artifacts | Written by humans + app CD; read by fan-out, policy tooling, dashboards |
| Fan-out workflow | Mapping a package release to affected repos; triggering Renovate | Creating the PR content | Registry, GitHub API |
| Renovate | Creating/rebasing/closing update PRs | Merging policy (configured by HTS) | GitHub, Cloudsmith |
| Update Policy Service | Per-app, per-platform, per-channel rules: min/latest build, messages, grace periods | Which packages a build contains (it receives that) | Installed apps; written by release managers/tooling |
| `hts_update` package (in-app) | Reading the manifest, fetching and caching policy, deciding, showing UI | Policy values | Update Policy Service, store / installer |
| HTS backend (APIs) | Server-side enforcement (HTTP 426 for unsupported builds) | — | Installed apps |

### 4.2 What HTS develops vs. what is configured

| Built by HTS | Configured (existing tools) |
|---|---|
| The `hts_*` packages themselves (migrated from the Standard Model app) | GitHub organization, branch protection, environments |
| `tool/check_layers.dart` (dependency rule check) | Melos workspace scripts |
| `hts_tools` package: App Manifest generator, lock-diff guard, release-record writer | Cloudsmith org/repository, tokens |
| Registry schema + validation workflow + index generator | Renovate config (shared preset) |
| Fan-out workflow (≈100 lines) | GitHub Actions workflows (templates given in this document) |
| Reusable app workflows (`hts-org/hts-workflows`) | Play Console tracks, staged rollout |
| `hts_update` package (policy client + force-update UI) | Cloudflare R2 + CDN for policy files (or Firebase Remote Config) |
| Policy repo `hts_update_policies` + publish workflow; 426 middleware in HTS backends | Crashlytics, alerts, chat webhooks |
| `hts-policy` CLI to compute min builds from registry (§13.7) | |

---

## 5. Standard Model Monorepo Design

### 5.1 Why one monorepo for the packages [RECOMMENDED]

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| **One monorepo for all `hts_*` packages** | One PR can change `hts_core` and its dependents together; one CI config; one set of lint rules; cross-package refactors are atomic; local development needs no publishing | CI must be smart about *what changed* (solved by Melos filters); repository permissions are per repo, not per package (solved by CODEOWNERS) | **Chosen** |
| One repository per package | Fine-grained permissions; tiny CIs | A change to `hts_core` + `hts_auth` needs 2 PRs, 2 releases, and a temporary broken window; duplicated CI config ×N; local work requires `dependency_overrides` juggling | Rejected for HTS's size |
| Apps inside the same monorepo as packages | Everything always on latest; no registry needed | Contradicts BR-6/BR-7 (independent apps, own CI, own release cadence); every app breaks when a package breaks; permissions for client apps get mixed | Rejected (apps stay in their own repos) |

The **applications are deliberately not in the monorepo.** Independent repositories give each app its own access control, release cadence and CI, which is exactly what makes "update only the apps that use `hts_auth`" meaningful.

### 5.2 Repository structure

```text
hts_standard_model/
├── pubspec.yaml                 # workspace root: lists members + Melos config (Melos 8)
├── analysis_options.yaml        # shared lints (all packages include it)
├── README.md                    # how to work in the repo
├── CONTRIBUTING.md              # commit convention, release process
├── .github/
│   ├── CODEOWNERS               # package owners → required reviewers
│   ├── renovate.json            # keeps third-party deps of the packages fresh
│   └── workflows/
│       ├── platform-ci.yml      # PR validation (§10.2)
│       ├── release-prepare.yml  # opens the Release PR (§10.4)
│       ├── release-publish.yml  # tags + publishes merged versions (§10.5)
│       └── fan-out.yml          # package released → trigger affected apps (§9)
├── tool/
│   ├── check_layers.dart        # enforces dependency rules (§5.4)
│   └── verify_published.sh      # checks a version is visible in Cloudsmith
├── apps/
│   └── hts_showcase/            # internal demo app (today's showcase), NOT shipped to users
└── packages/
    ├── hts_lints/               # shared analysis_options as a package (optional)
    ├── hts_core/                # config, DI, logging, errors, cache, utils, extensions
    ├── hts_ui/                  # theme, design tokens, shared widgets
    ├── hts_l10n/                # shared strings (en/ar), date/number formatting
    ├── hts_net/                 # ApiClient, ApiResult, interceptors, tokens, SSL pinning, connectivity
    ├── hts_auth/                # login/sign-up/reset/OTP, session, roles, RoleGate
    ├── hts_biometric/           # biometric login + app lock (depends on hts_auth)
    ├── hts_firebase/            # Firebase init, messaging, crash reporting adapters
    ├── hts_permissions/
    ├── hts_camera/
    ├── hts_location/
    ├── hts_upload/
    ├── hts_onboarding/
    ├── hts_update/              # App Manifest reader + update policy client + force-update UI (§13)
    └── hts_tools/               # dev-only CLI for apps: gen_manifest, verify_manifest, lock_diff, release_record (§12)
```

Each package follows the same internal layout:

```text
packages/hts_auth/
├── pubspec.yaml          # name, version, publish_to (Cloudsmith), resolution: workspace
├── CHANGELOG.md          # generated by `melos version`, edited in the Release PR
├── README.md             # what it does, setup, configuration keys, example
├── lib/
│   ├── hts_auth.dart     # the ONLY public entry point (exports)
│   └── src/              # private implementation (never imported by apps)
├── test/
└── example/              # minimal app proving the package works alone (optional but recommended)
```

**Rule:** apps import only `package:hts_auth/hts_auth.dart`. Everything under `lib/src/` is private API; changing it is not a breaking change. This is what makes semantic versioning (SemVer) enforceable (§5.7, §10.6).

### 5.3 Mapping the existing Standard Model to packages

The current app (`standerd_flutter_application_model`) already has clean module boundaries and four extracted packages (`app_permissions`, `app_camera`, `app_location`, `app_upload`). Migration is mostly *moving* code, not rewriting it:

| Current location | Target package | Notes |
|---|---|---|
| `lib/core/config`, `di`, `cache`, `error`, `utils`, `extensions`, `cubits` (BasicCubit) | `hts_core` | No UI widgets, no feature code |
| `lib/core/theme`, `lib/core/widgets` | `hts_ui` | Depends on `hts_core` |
| `lib/l10n` (shared strings), date/number extensions | `hts_l10n` | Feature-specific strings move with their feature |
| `lib/core/network` (api, interceptors, tokens, ssl, connectivity) | `hts_net` | Depends on `hts_core` |
| `lib/features/auth` (+ OTP) | `hts_auth` | Depends on `hts_net`, `hts_ui` |
| `lib/features/biometric` | `hts_biometric` | Depends on `hts_auth` |
| `lib/core/firebase` | `hts_firebase` | Optional per app |
| `lib/features/onboarding` | `hts_onboarding` | |
| `packages/app_permissions`, `app_camera`, `app_location`, `app_upload` | `hts_permissions`, `hts_camera`, `hts_location`, `hts_upload` | Rename + publish |
| `lib/showcase` | `apps/hts_showcase` | Becomes the internal demo/regression app |
| *(new)* | `hts_update` | Runtime update check (§13) |

**Composition pattern [RECOMMENDED]:** today the app wires every feature in one `injection.dart` and one router. In the package world each package exposes a module object, and each app lists only the modules it uses:

```dart
// packages/hts_core/lib/src/module/hts_module.dart
abstract class HtsModule {
  String get name;                                     // 'hts_auth'
  void register(GetIt di, HtsConfig config);           // its services and cubits
  Map<String, WidgetBuilder> get routes => const {};   // its screens
  List<LocalizationsDelegate<Object>> get localizationsDelegates => const [];
  Future<void> init() async {}                         // optional async start-up
}

// app_b/lib/main.dart
Future<void> main() => runHtsApp(
  config: HtsConfig.fromEnvironment(),
  modules: [CoreModule(), NetModule(), AuthModule(), CameraModule(), UpdateModule()],
  home: (_) => const AppBHome(),
);
```

An app that does not list `CameraModule` does not depend on `hts_camera`, so its binary contains no camera code, plugin or permission.

### 5.4 Package boundaries and dependency rules [REQUIRED]

Packages are arranged in **layers**. A package may depend only on packages in a *lower* layer (or explicitly allowed siblings):

```text
Layer 3  Features      hts_auth  hts_biometric* hts_onboarding  hts_update
Layer 2  Capabilities  hts_net  hts_firebase  hts_permissions  hts_camera  hts_location  hts_upload
Layer 1  Foundation    hts_ui  hts_l10n
Layer 0  Core          hts_core
                       (* hts_biometric → hts_auth is an explicitly allowed same-layer edge)
```

| Rule | Why |
|---|---|
| R1. No upward or circular dependencies. | Pub itself tolerates some dependency cycles; they make release order and versioning ambiguous. A CI check forbids them. |
| R2. Same-layer edges must be listed in `tool/layers.yaml`. | Keeps the graph intentional. |
| R3. `hts_core` depends on no other `hts_*` package and on as few third-party packages as possible. | Every app pulls `hts_core`; its weight and its breaking changes affect everyone. |
| R4. Communication upward goes through interfaces in lower layers. | E.g. `hts_net` needs a token but must not import `hts_auth`: it defines `TokenProvider` and `hts_auth` implements it. This is how today's code already avoids the cycle. |
| R5. A capability package must not force a plugin on apps that don't use it. | Native plugins add permissions and binary size. |

`tool/check_layers.dart` reads every `packages/*/pubspec.yaml`, builds the graph of `hts_*` dependencies, and fails if a rule is broken. It runs in Platform CI (§10.2). Sketch:

```dart
// tool/check_layers.dart  (run: dart run tool/check_layers.dart)
import 'dart:io';
import 'package:yaml/yaml.dart';

void main() {
  final layers = loadYaml(File('tool/layers.yaml').readAsStringSync()) as YamlMap;
  final layerOf = <String, int>{
    for (final entry in (layers['layers'] as YamlMap).entries)
      for (final pkg in entry.value as YamlList) pkg as String: entry.key as int,
  };
  final allowed = {
    for (final e in (layers['allowed_same_layer'] as YamlList)) '${e[0]}->${e[1]}',
  };
  var failed = false;
  for (final dir in Directory('packages').listSync().whereType<Directory>()) {
    final spec = loadYaml(File('${dir.path}/pubspec.yaml').readAsStringSync()) as YamlMap;
    final from = spec['name'] as String;
    if (!layerOf.containsKey(from)) continue;              // e.g. hts_tools (dev-only CLI)
    final deps = {...?(spec['dependencies'] as YamlMap?)?.keys}.cast<String>();
    for (final to in deps.where(layerOf.containsKey)) {
      final ok = layerOf[to]! < layerOf[from]! ||
          (layerOf[to] == layerOf[from] && allowed.contains('$from->$to'));
      if (!ok) {
        stderr.writeln('✗ $from (layer ${layerOf[from]}) may not depend on $to (layer ${layerOf[to]})');
        failed = true;
      }
    }
  }
  if (failed) exit(1);
  stdout.writeln('✓ dependency layers OK');
}
```

```yaml
# tool/layers.yaml
layers:
  0: [hts_core]
  1: [hts_ui, hts_l10n]
  2: [hts_net, hts_firebase, hts_permissions, hts_camera, hts_location, hts_upload]
  3: [hts_auth, hts_biometric, hts_onboarding, hts_update]
allowed_same_layer:
  - [hts_biometric, hts_auth]
```

### 5.5 Melos and the pub workspace configuration

Melos (version 7 and later; current major is 8) is built on **Dart pub workspaces** (Dart ≥ 3.6): the root `pubspec.yaml` lists the member packages, there is one shared `pubspec.lock` for the whole workspace, and Melos's configuration lives in the root `pubspec.yaml` under a `melos:` key (the separate `melos.yaml` of Melos ≤ 6 no longer exists). Melos 8 requires Dart ≥ 3.9. The brief's `melos.yaml` is therefore replaced by the root `pubspec.yaml` below. **[CORRECTION]**

```yaml
# hts_standard_model/pubspec.yaml  (workspace root — never published)
name: hts_standard_model_workspace
publish_to: none

environment:
  sdk: ^3.13.0

workspace:
  - apps/hts_showcase
  - packages/hts_core
  - packages/hts_ui
  - packages/hts_l10n
  - packages/hts_net
  - packages/hts_auth
  - packages/hts_biometric
  - packages/hts_firebase
  - packages/hts_permissions
  - packages/hts_camera
  - packages/hts_location
  - packages/hts_upload
  - packages/hts_onboarding
  - packages/hts_update
  - packages/hts_tools

dev_dependencies:
  melos: ^8.10.0         # pin to the exact minor the team validated
  yaml: ^3.1.0           # used by tool/*.dart

melos:
  repository: https://github.com/hts-org/hts_standard_model

  ignore:
    - apps/**            # the showcase app is never versioned or published

  command:
    version:
      branch: main                       # versioning only allowed from main
      message: "chore(release): publish packages\n\n{new_package_versions}"
      linkToCommits: true
      workspaceChangelog: true           # root CHANGELOG.md summarizing every release
      updateGitTagRefs: false
    bootstrap:
      runPubGetInParallel: true

  scripts:
    format:check:
      run: dart format --output=none --set-exit-if-changed .
    analyze:
      exec: flutter analyze --fatal-infos
    test:
      exec: flutter test --coverage
      packageFilters:
        dirExists: test
    layers:
      run: dart run tool/check_layers.dart
    publish:dry:
      exec: dart pub publish --dry-run
      packageFilters:
        noPrivate: true
```

Each member package opts into the workspace and names its registry:

```yaml
# packages/hts_auth/pubspec.yaml
name: hts_auth
description: HTS authentication — login, sign-up, password reset, OTP, session, roles.
version: 1.2.0
repository: https://github.com/hts-org/hts_standard_model/tree/main/packages/hts_auth
publish_to: https://dart.cloudsmith.io/hts/hts-dart/    # §6
resolution: workspace

environment:
  sdk: ^3.13.0
  flutter: ">=3.47.0"

dependencies:
  flutter:
    sdk: flutter
  hts_core:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.4.0
  hts_net:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.1.0
  flutter_bloc: ^9.1.1
  pinput: ^5.0.1

dev_dependencies:
  flutter_test:
    sdk: flutter
```

**How local resolution works.** Inside the workspace, a dependency on another *workspace member* (`hts_core`) is resolved to the local folder, not downloaded, provided the local version satisfies the constraint (`^1.4.0`). The `hosted:` URL is what external consumers (apps) will use after publishing. So a developer changing `hts_core` and `hts_auth` together sees both changes immediately with no publishing, and the published `hts_auth` still declares a real, resolvable dependency on the published `hts_core`. **[ASSUMPTION — verify in the Phase 1 spike (§19) with the exact Flutter version: that `dart pub publish --dry-run` accepts hosted-URL dependencies on workspace siblings, and that workspace resolution prefers the local member.]**

### 5.6 Local developer workflow

```bash
# one-time
dart pub global activate melos 8.10.1       # or use the dev_dependency: dart run melos …
dart pub token add https://dart.cloudsmith.io/hts/hts-dart/    # paste a personal read token (§6.5)

# daily
git clone git@github.com:hts-org/hts_standard_model.git && cd hts_standard_model
melos bootstrap                 # = dart pub get for the whole workspace + links members
melos run analyze               # all packages
melos exec --scope=hts_auth -- flutter test         # one package
melos exec --diff=origin/main --include-dependents -- flutter test   # what my branch affects
cd apps/hts_showcase && flutter run --dart-define-from-file=config/dev.json
```

**Testing a package change inside a real app before release** (app repos are outside the workspace): in the app, temporarily add

```yaml
# app_a/pubspec_overrides.yaml   — NEVER commit (add to .gitignore)
dependency_overrides:
  hts_auth:
    path: ../hts_standard_model/packages/hts_auth
```

`pubspec_overrides.yaml` is read by pub automatically, so `pubspec.yaml` stays clean. App CI fails if this file is committed (§11.2).

### 5.7 Independent versioning, breaking changes and compatibility

- **Independent versions [RECOMMENDED].** `hts_auth` can be 3.1.0 while `hts_core` is 1.8.2. Melos computes each package's next version only from commits that touched that package's folder. A fixed/locked single version for all packages would force pointless updates on every app.
- **SemVer contract for `hts_*`:**

| Change in public API (`lib/hts_x.dart` exports) | Bump | Example |
|---|---|---|
| Bug fix, internal refactor, performance | **patch** 1.2.0 → 1.2.1 | `fix(hts_auth): refresh token race` |
| New optional parameter, new class, new feature, deprecation | **minor** 1.2.1 → 1.3.0 | `feat(hts_auth): add passkey login` |
| Removed/renamed API, changed behaviour apps rely on, new *required* config, raised minimum Flutter/Dart SDK, new required native permission | **major** 1.3.0 → 2.0.0 | `feat(hts_auth)!: replace AuthCubit with AuthController` |

- **Pre-1.0 caveat:** in Dart, `^0.3.0` means `>=0.3.0 <0.4.0`, so a *minor* bump in 0.x is breaking. **[RECOMMENDED]** start the first published versions at **1.0.0** to get normal SemVer semantics.
- **Deprecation policy [RECOMMENDED]:** mark with `@Deprecated('Use X; removed in 2.0.0')` for at least one minor release before removal. The analyzer shows the warning in every app's update PR, giving teams time.
- **Support window [RECOMMENDED]:** the latest major receives all fixes; the previous major receives **security fixes only** for 6 months after the new major, from a maintenance branch `release/hts_auth-1.x`. Older majors are unsupported, and apps still on them are listed by the registry (§8) so they can be scheduled for migration.
- **Dependency constraints between packages:** use caret constraints (`^1.4.0`). When `hts_core` makes a major release, Melos's version command updates the constraint in dependent packages and bumps them too, so `hts_auth` is republished pointing at the new `hts_core`.

### 5.8 Documentation and changelogs

| Artifact | How it is produced | Where it lives |
|---|---|---|
| Package `CHANGELOG.md` | Generated by `melos version` from Conventional Commits; edited by humans in the Release PR (add migration notes for majors) | In each package; shipped inside the published archive |
| Workspace `CHANGELOG.md` | Generated (`workspaceChangelog: true`) | Repo root |
| Package `README.md` | Hand-written; template: purpose, install, configuration keys, usage, platform setup (permissions, Info.plist), example | Each package |
| API reference | `dart doc` run in CI per release; uploaded as a build artifact or to an internal docs site [OPTIONAL] | CI artifacts / internal site |
| Migration guides | Required for every major: `MIGRATION.md` section in the package | Each package; linked from the update PR description |
| Architecture decisions | Short ADR (Architecture Decision Record) files | `docs/adr/` |

---

## 6. Cloudsmith Configuration

**What Cloudsmith is in this architecture:** a private, access-controlled Dart package host. Packages go in when the Standard Model releases; apps and CI download them during `pub get`. **It is not an APK distribution service and not the Apps Registry.** **[CORRECTION]**

### 6.1 Organization and repository setup

| Item | Value [RECOMMENDED] | Notes |
|---|---|---|
| Organization (workspace) slug | `hts` | Appears in every URL; choose once, hard to change. |
| Repository | `hts-dart` (format: Dart), private | One repository for all `hts_*` packages. |
| Repository URL (for pub) | `https://dart.cloudsmith.io/hts/hts-dart/` | Format `https://dart.cloudsmith.io/OWNER/REPOSITORY/` (Cloudsmith Dart docs). |
| Teams | `platform-publishers` (write), `app-developers` (read), `ci-readers` (read) | Map to GitHub teams. |
| Service accounts | `svc-platform-release` (write to `hts-dart` only), `svc-ci-read` (read only) | Used by GitHub Actions; never personal tokens. |
| Upstream proxy for pub.dev | Off at first [OPTIONAL later] | If enabled, apps could point *all* resolution at Cloudsmith (caching, an allow-list for third-party packages). Adds complexity and bandwidth; only worth it for supply-chain control (§17). |

Setup steps:

1. Create the Cloudsmith account and the `hts` workspace. Turn on single sign-on (SSO) if the plan includes it; otherwise enforce two-factor authentication (2FA) for all members.
2. Create repository `hts-dart` → format **Dart** → visibility **Private**.
3. Create the teams and service accounts above and grant repository privileges (Read / Write). Give the release service account no admin rights.
4. Generate an API key for each service account. Store them as GitHub **organization secrets** restricted to the repositories that need them (§6.4).
5. Set a retention policy (§6.7) and turn on **"prevent overwriting"** of existing versions (package immutability). Pub clients assume a version never changes.

### 6.2 Separating development, staging and production

| Option | How | When |
|---|---|---|
| **A. One repo + prerelease versions [RECOMMENDED to start]** | Test builds are published as `1.3.0-dev.1`, `1.3.0-rc.1` to `hts-dart`. Pub never picks a prerelease unless the constraint asks for one (`^1.3.0-dev.1`). | Small team; simplest auth (one URL everywhere). |
| B. Two repos `hts-dart-dev` and `hts-dart` | CI publishes every merged change to `-dev`; releases are *promoted* (copied) to `hts-dart`. | Many teams consuming unreleased builds; needs promotion tooling. |
| C. Three repos dev/stage/prod | As B, with staging promotion and approval. | Regulated environments. Usually overkill. |

Note that with B/C an app's `hosted:` URL changes between environments, which in pub means editing `pubspec.yaml`. That is why A is recommended until there is a concrete need.

### 6.3 Publishing configuration

The package declares where it publishes (`publish_to`, §5.5). Cloudsmith supports native `dart pub publish` to a repository named in `publish_to` (files up to 200 MB). For larger archives the Cloudsmith CLI can upload instead (`cloudsmith push dart hts/hts-dart hts_auth-1.2.1.tar.gz`). `hts_*` packages are far below that limit.

```bash
# Run by release-publish.yml only (§10.5), from the package folder:
cd packages/hts_auth
dart pub publish --dry-run          # validates pubspec, files, size, warnings
dart pub publish --force            # --force = no interactive confirmation in CI
```

### 6.4 GitHub Actions secrets

| Secret (organization level) | Value | Allowed repositories | Used by |
|---|---|---|---|
| `CLOUDSMITH_PUBLISH_TOKEN` | API key of `svc-platform-release` | `hts_standard_model` only | `release-publish.yml` |
| `CLOUDSMITH_READ_TOKEN` | API key of `svc-ci-read` | all app repos, `hts_standard_model`, `hts_apps_registry` | CI `pub get`, Renovate |

**[RECOMMENDED]** Put the publish secret in a GitHub **Environment** called `package-release` whose deployment branches are limited to `main`, so the secret is unavailable to PR workflows and feature branches. **Plan note [CORRECTION]:** on GitHub Free/Pro/Team, environment *required reviewers* and wait timers work only in public repositories. On the recommended Team plan the human approval for publishing is therefore the **Release PR approval** (2 reviewers, §10.4): only a merged Release PR can reach `main` and trigger publishing. GitHub Enterprise adds environment required reviewers as a second gate.

### 6.5 Authenticating `dart pub`

Pub stores per-host tokens and sends them as `Authorization: Bearer <token>`.

```bash
# Developer machine (once): personal Cloudsmith API key with read access
dart pub token add https://dart.cloudsmith.io/hts/hts-dart/
# (pub prompts for the token; it is stored in the user's pub-tokens.json)

# CI: read the token from an environment variable, never write it in logs or files
export CLOUDSMITH_READ_TOKEN=***              # injected from GitHub secrets
dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN
```

With `--env-var`, pub stores only the variable *name*; the secret stays in the environment. GitHub Actions masks it in logs.

```yaml
# Reusable step in every workflow that resolves hts_* packages
- name: Authenticate to HTS package registry
  env:
    CLOUDSMITH_READ_TOKEN: ${{ secrets.CLOUDSMITH_READ_TOKEN }}
  run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN
```

### 6.6 Consuming from an application

See §7.2. `flutter pub get` downloads `hts_*` from Cloudsmith and everything else from pub.dev. If authentication is missing, pub fails with an HTTP 401/403 for `dart.cloudsmith.io`. CI must fail at that point (it does by default).

### 6.7 Versions, retention, failed and duplicate publishing

| Situation | Behaviour / handling |
|---|---|
| Publishing a version that already exists | Rejected (immutability). `release-publish.yml` first checks whether the version exists (Cloudsmith API or `dart pub` metadata) and **skips** it, so re-running the workflow is safe (idempotent). |
| Publish failed mid-way | Nothing is visible to consumers until the upload completes. The workflow retries up to 3 times with back-off, then fails the job and alerts. The Git tag is created **after** a verified publish, so a failed publish leaves no misleading tag. |
| Bad version published | Never delete or overwrite (apps' lock files may already reference it, and deletion breaks reproducible builds). Publish a fixed version (patch) and mark the bad one *retracted* in its pubspec (`retracted` is supported by pub.dev; on a private registry support depends on the host, so also record it in `CHANGELOG.md` and the policy tooling, §13.7). **[ASSUMPTION — verify retraction support in Cloudsmith during the spike.]** |
| Retention | Keep **all** released versions of `hts_*` indefinitely (they are tiny: typically < 1 MB). Delete prereleases (`-dev.*`) older than 90 days with a retention rule. |
| Access | Developers: read. Release service account: write to `hts-dart`. Nobody publishes from a laptop: personal accounts have read only. |

---

## 7. Application Integration

### 7.1 Application repository structure

```text
app_a/
├── pubspec.yaml               # chosen hts_* packages + constraints
├── pubspec.lock               # COMMITTED — exact resolved versions (apps must commit it)
├── hts-app.yaml               # app identity for the registry (§8.4)
├── renovate.json              # extends the HTS shared preset (§9.3)
├── config/                    # dev.json / stage.json / prod.json (dart-define files)
├── release/production.yaml    # promotion request: build + rollout fraction (§11.3), changed only via PR
├── (dev_dependency hts_tools)  # gen_manifest, lock_diff, release_record CLIs (§12)
├── lib/
│   ├── main.dart              # runHtsApp(modules: [...])
│   └── generated/             # hts_manifest.g.dart (generated, git-ignored)
├── android/  ios/
└── .github/workflows/
    ├── app-ci.yml             # PR validation (§11.1)
    └── app-release.yml        # build, sign, distribute, record (§11.3)
```

### 7.2 Consuming packages

```yaml
# app_a/pubspec.yaml
name: app_a
publish_to: none
version: 1.4.0+57               # versionName 1.4.0, versionCode 57 (see §7.4)

environment:
  sdk: ^3.13.0
  flutter: 3.47.7               # [RECOMMENDED] pin the exact Flutter version per app (also in CI)

dependencies:
  flutter:
    sdk: flutter
  hts_core:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.4.0
  hts_net:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.1.0
  hts_auth:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.2.0
  hts_update:
    hosted: https://dart.cloudsmith.io/hts/hts-dart/
    version: ^1.0.0
```

Only HTS packages use the `hosted:` URL; third-party packages still come from pub.dev. Authentication to Cloudsmith is configured once per machine/CI with `dart pub token add` (§6.5).

### 7.3 `pubspec.yaml` vs `pubspec.lock` vs versions

| Concept | Lives in | Example | Who changes it | Meaning |
|---|---|---|---|---|
| **Dependency constraint** | `pubspec.yaml` | `hts_auth: ^1.2.0` | Developer / Renovate (only for majors or minimum bumps) | The *range* of versions the app accepts: `>=1.2.0 <2.0.0` |
| **Resolved version** | `pubspec.lock` | `hts_auth 1.2.1` | `pub get` / `pub upgrade` / Renovate | The *exact* version this commit builds with. Committed for apps, so every build is reproducible. |
| **Package version** | package `pubspec.yaml` `version:` | `1.2.1` | Standard Model release process | Identity of a published artifact in Cloudsmith. Immutable once published. |
| **App version (name)** | app `pubspec.yaml` `version:` before `+` | `1.4.0` | App team | Human/marketing version; shown in store. Becomes Android `versionName` and iOS `CFBundleShortVersionString`. |
| **Build number** | app `pubspec.yaml` after `+`, or `--build-number` | `57` | App CD (§11.3) | Android `versionCode` (must strictly increase for every upload to Play, max 2,100,000,000) and iOS `CFBundleVersion`. **The update policy compares this number** (§13). |

Important consequences:

- `pubspec.yaml` saying `^1.2.0` does **not** tell you what a build contains. Only `pubspec.lock` at the released commit does. The registry and the App Manifest therefore read `pubspec.lock`.
- A package release has **no effect** on an app until a new commit changes that app's `pubspec.lock` and a new build is made from it.
- `flutter pub get` with an existing lock file keeps the locked versions. `flutter pub upgrade hts_auth` moves only `hts_auth` (and, if necessary, its own dependencies) to the newest version **allowed by the constraint**. Whether that is the version you expect must be verified (§9.4).

### 7.4 Android `versionName` / `versionCode` strategy

| Strategy | How | Pros | Cons |
|---|---|---|---|
| CI run number | `--build-number=$((BASE + GITHUB_RUN_NUMBER))` | Monotonic, no state | Re-running a workflow creates gaps (harmless); changing workflow file resets numbering unless `BASE` is raised |
| Query store | Read highest `versionCode` via Play Developer API, +1 | Always correct for Play | Needs API access; doesn't work for private channel without its own API |
| **Registry counter [RECOMMENDED]** | App CD reads `latest_build` from the registry record and uses +1; the release record write (§11.3) is the "commit" | One source for both Play and private channels; also gives the registry its data | The CD job must hold a concurrency lock per app (GitHub `concurrency:` group) |

The App Manifest records the build number actually used (§12).

### 7.5 Direct vs. transitive HTS dependencies

`app_a` may depend directly only on `hts_auth`, yet its `pubspec.lock` also contains `hts_core` and `hts_net` as **transitive** dependencies. This matters:

- A fix in `hts_core` affects `app_a` even though `app_a/pubspec.yaml` never mentions `hts_core`.
- Therefore **the registry and the fan-out read `pubspec.lock`, which lists direct and transitive packages** (the `dependency:` field says `direct main`, `direct dev`, or `transitive`). Scanning only `pubspec.yaml` would miss affected apps. **[REQUIRED]**
- To move a transitive package forward, the update command is `flutter pub upgrade hts_core` (allowed even though it is transitive) or, if `hts_auth`'s own constraint blocks it, a new `hts_auth` release is needed. Renovate handles lock-file-only updates of transitive dependencies with `"lockFileMaintenance"` or by `pub upgrade <name>`; §9.4 shows the custom fallback.
- **[RECOMMENDED]** Apps should list every `hts_*` package they *import* directly in `pubspec.yaml` (the `depend_on_referenced_packages` lint enforces this). Transitive-only ones remain transitive.

---

## 8. Central Apps Registry

### 8.1 What the registry must answer

1. Which apps exist, who owns them, where is the repo, what is their application ID / bundle ID?
2. How is each app distributed (Play, App Store, Managed Play, HTS server) and what is its lifecycle state (active, maintenance, deprecated, archived)?
3. For each app, **which `hts_*` package versions are in its latest released build per channel** (and in earlier builds still in use)?
4. Given `hts_auth`, which apps use it at all (in their default branch), and which *released builds* contain a version below X?
5. What is each app's latest build number (feeds §7.4) and when was it released?

Questions 3 and 4 have two different meanings that must not be mixed:

| State | Source | Used for |
|---|---|---|
| **Development state** — what the default branch would build | `pubspec.lock` on `main` | Deciding where to open update PRs (fan-out) |
| **Pull Request state** — what an open PR would change | Renovate PR / branch | Nothing in the registry. PRs are tracked by GitHub, not by the registry. |
| **Released state** — what users actually have | Release record written by app CD *after* a successful upload | Policy calculations, security exposure reports, dashboards |

An unmerged Renovate PR updating `hts_auth` to 1.2.1 changes **neither** the development state nor the released state. A merged PR changes the development state. Only a successful release changes the released state. **[REQUIRED]**

### 8.2 Options compared

| Criterion | 1. PostgreSQL + API | 2. Git repo of YAML/JSON manifests | 3. GitHub API scanning only | 4. Cloudsmith metadata | 5. Hybrid (Git records + scan reconciliation) |
|---|---|---|---|---|---|
| Complexity | High: schema, API, auth, hosting, migrations | Low: files + JSON Schema + PRs | Medium: scanner code | n/a | Low–medium |
| Cost | Hosting + DB (small but nonzero) + maintenance time | Free (inside GitHub plan) | Free (API quota) | Included | Free |
| Scalability | Excellent | Good to ~50–100 apps and a few thousand release records; then slow to query | Degrades with repo count, API rate limits | n/a | Good to ~50–100 apps |
| Maintenance | Highest (server patching, backups) | Lowest | Medium (API changes) | n/a | Low |
| Automation | Full (any query) | Good (Actions read/write files; index generated) | Good for development state | **Cannot** tell who consumes a package: pub clients do not report dependents | Good |
| Accuracy for **released** state | Exact if CD writes to it | Exact if CD writes to it | **Wrong**: sees branches, not releases | — | Exact (release records) + drift detection (scan) |
| Security | Needs its own authN/Z, network exposure | GitHub permissions, signed commits, full audit history for free | Read-only token | — | GitHub permissions + audit history |
| Human review of changes | Needs an admin UI | Built in (PRs) | n/a | — | Built in |

**Why not option 4:** Cloudsmith can show download statistics, but a download is not a dependency (CI caches, developers' machines), and pub does not send "I am app_a" with requests. It cannot answer "who depends on `hts_auth`". **[CORRECTION]**

**Why not option 3 alone:** a scanner sees what the code *says*, not what was *shipped*. The registry would believe `app_b` is fixed as soon as the PR is merged, even if the release failed or is still at 5 % rollout.

### 8.3 Recommendation [RECOMMENDED]

**Option 5 (hybrid), implemented in Git first, with a defined path to PostgreSQL.**

- **Source of truth for app metadata:** `apps/<app_id>.yaml` files written by humans via PR (owner, repo, channels, lifecycle).
- **Source of truth for released state:** `releases/<app_id>/<channel>/<build>.json` records written **only** by each app's release CD through a GitHub App with write access to this repo, after the store upload succeeds, and updated when rollout status changes.
- **Development state:** the scheduled scan (nightly) and push-triggered sync write `state/<app_id>.json` from `pubspec.lock` on the default branch. It is labeled as development state everywhere.
- **Read model:** a workflow regenerates `index/packages.json` (package → apps → versions) on every change; tools read this one file.
- **Validation:** every PR to the registry is checked against JSON Schema; CODEOWNERS = platform team.

This critically refines HTS's initial preference: the hybrid is right, but **scanning is not a source of truth for releases, and a database is not needed on day one.** It becomes worthwhile when any trigger in §8.6 occurs.

### 8.4 Registry repository layout and formats

```text
hts_apps_registry/
├── schema/
│   ├── app.schema.json
│   └── release.schema.json
├── apps/
│   ├── app_a.yaml
│   ├── app_b.yaml
│   └── app_c.yaml
├── state/                         # development state, written by sync/scan (bot)
│   ├── app_a.json
│   └── …
├── releases/                      # released state, written by app CD (bot)
│   └── app_a/
│       └── android-play/
│           ├── 56.json
│           └── 57.json
├── index/
│   └── packages.json              # generated read model
└── .github/workflows/
    ├── validate.yml               # schema check on PR
    ├── scan.yml                   # nightly reconciliation (§8.5)
    └── build-index.yml            # regenerate index/packages.json
```

```yaml
# apps/app_a.yaml  — written by humans
app_id: app_a
display_name: HTS Field Sales
lifecycle: active                  # active | maintenance | deprecated | archived
owners: ["@hts-org/team-sales"]
repository: hts-org/app_a
default_branch: main
platforms:
  android:
    application_id: com.hts.fieldsales
    channels:
      - id: android-play
        type: google_play            # google_play | managed_play | hts_server | firebase_app_distribution
        store_url: https://play.google.com/store/apps/details?id=com.hts.fieldsales
  ios:
    bundle_id: com.hts.fieldsales
    channels:
      - id: ios-appstore
        type: app_store
        store_url: https://apps.apple.com/app/id0000000000
update_automation:
  enabled: true                      # false for archived/unmaintained apps (§9.7)
  automerge_patch: false             # §9.6
policy_service_key: app_a            # key used by the Update Policy Service
```

```json
// releases/app_a/android-play/57.json — written by app CD, never by hand
{
  "app_id": "app_a",
  "channel": "android-play",
  "app_version": "1.4.0",
  "build_number": 57,
  "git_sha": "3f9c2e1…",
  "git_tag": "v1.4.0+57",
  "built_at": "2026-11-20T10:14:03Z",
  "flutter_version": "3.47.7",
  "lockfile_sha256": "b1e4…",
  "packages": {
    "hts_core": "1.4.2",
    "hts_net": "1.1.0",
    "hts_auth": "1.2.1",
    "hts_update": "1.0.3"
  },
  "status": "in_rollout",            // uploaded | internal | closed | in_rollout | completed | halted | superseded
  "rollout_fraction": 0.2,
  "status_history": [
    {"status": "uploaded",   "at": "2026-11-20T10:20:11Z", "by": "app-release.yml#812"},
    {"status": "internal",   "at": "2026-11-20T10:21:40Z", "by": "app-release.yml#812"},
    {"status": "in_rollout", "at": "2026-11-21T08:00:00Z", "by": "promote.yml#90", "fraction": 0.2}
  ]
}
```

```json
// index/packages.json — generated read model (excerpt)
{
  "generated_at": "2026-11-21T08:02:00Z",
  "packages": {
    "hts_auth": {
      "development": { "app_a": "1.2.1", "app_b": "1.2.0" },
      "released":    {
        "app_a": {"android-play": {"build": 57, "version": "1.2.1", "status": "in_rollout"}},
        "app_b": {"android-play": {"build": 33, "version": "1.1.4", "status": "completed"}}
      }
    }
  }
}
```

**Database schema (for when the registry moves to PostgreSQL, §8.6):** the same model, normalized.

```sql
CREATE TABLE app (
  app_id          text PRIMARY KEY,
  display_name    text NOT NULL,
  repository      text NOT NULL UNIQUE,         -- 'hts-org/app_a'
  lifecycle       text NOT NULL CHECK (lifecycle IN ('active','maintenance','deprecated','archived')),
  owners          text[] NOT NULL,
  automation      boolean NOT NULL DEFAULT true,
  created_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE channel (
  channel_id      text NOT NULL,
  app_id          text NOT NULL REFERENCES app,
  platform        text NOT NULL CHECK (platform IN ('android','ios')),
  type            text NOT NULL,                 -- google_play, managed_play, hts_server, app_store
  store_url       text,
  package_id      text NOT NULL,                 -- applicationId / bundle id
  PRIMARY KEY (app_id, channel_id)
);

CREATE TABLE release (
  release_id      bigserial PRIMARY KEY,
  app_id          text NOT NULL,
  channel_id      text NOT NULL,
  app_version     text NOT NULL,
  build_number    integer NOT NULL,
  git_sha         text NOT NULL,
  lockfile_sha256 text NOT NULL,
  status          text NOT NULL,
  rollout_fraction numeric(4,3),
  built_at        timestamptz NOT NULL,
  FOREIGN KEY (app_id, channel_id) REFERENCES channel,
  UNIQUE (app_id, channel_id, build_number)       -- idempotent writes
);

CREATE TABLE release_package (
  release_id      bigint NOT NULL REFERENCES release ON DELETE CASCADE,
  package         text NOT NULL,                   -- 'hts_auth'
  version         text NOT NULL,                   -- '1.2.1'
  dependency_kind text NOT NULL CHECK (dependency_kind IN ('direct','transitive')),
  PRIMARY KEY (release_id, package)
);

CREATE TABLE dev_state_package (                   -- development state from default branch
  app_id          text NOT NULL REFERENCES app,
  package         text NOT NULL,
  version         text NOT NULL,
  dependency_kind text NOT NULL,
  scanned_sha     text NOT NULL,
  scanned_at      timestamptz NOT NULL,
  PRIMARY KEY (app_id, package)
);

CREATE TABLE release_status_event (
  release_id      bigint NOT NULL REFERENCES release,
  status          text NOT NULL,
  fraction        numeric(4,3),
  at              timestamptz NOT NULL DEFAULT now(),
  actor           text NOT NULL
);

-- "Which apps have a released, not superseded build containing hts_auth < 1.2.1?"
-- (version comparison done in application code or with a semver extension)
```

### 8.5 Initial bootstrap and reconciliation

```text
Step 1  Create hts_apps_registry repo, schemas, validate.yml.                       (platform team)
Step 2  Install the "HTS Registry Bot" GitHub App on the org with:
        - contents:read on all app repos (scan)
        - contents:write on hts_apps_registry only (records)
Step 3  Run scan.yml once in "discover" mode:
        - list org repos with GitHub API (GET /orgs/hts-org/repos)
        - keep repos whose root contains pubspec.yaml AND (hts-app.yaml OR any hts_* in pubspec.lock)
        - for each: read hts-app.yaml (app_id, channels) — if missing, open an issue in that repo
        - parse pubspec.lock at default branch HEAD → hts_* packages, versions, direct/transitive
        - open ONE PR to the registry adding apps/<id>.yaml + state/<id>.json for review
Step 4  Humans review/complete the app metadata (owners, store URLs, lifecycle) and merge.
Step 5  Seed released state: for each app, run its app-release.yml in "record-only" mode
        against the commit/tag of the build currently in production (or import Play's current
        versionCode and the lockfile at that tag). Records are marked "source": "backfill".
        Where the production commit is unknown, record status "unknown" — never guess.
Step 6  From now on:
        - app CD writes release records (§11.3)
        - push to an app's default branch → sync workflow updates state/<id>.json
        - scan.yml nightly: re-reads every app's lockfile, compares with state/,
          and opens a "drift" issue when they differ (e.g. sync failed) or when an
          app repo has no hts-app.yaml.
```

`hts-app.yaml` in each app repository is the small file that makes discovery deterministic:

```yaml
# app_a/hts-app.yaml
app_id: app_a
registry: hts-org/hts_apps_registry
```

### 8.6 When to move from Git to PostgreSQL

Move when **any** of these is true: more than ~50 active apps or > 5,000 release records; a web dashboard needs ad-hoc queries; several systems need to write concurrently; or the policy service should read registry data live. The JSON files map 1:1 to the schema above, so migration is a one-time import script; writers (app CD) switch from "commit a file" to "POST /releases" behind the same GitHub App identity.

### 8.7 Registry vs. Update Policy Service

| | Central Apps Registry | Update Policy Service |
|---|---|---|
| Purpose | Engineering inventory and history | Runtime decision for installed apps |
| Read by | Tooling, people, CI | Every app start (millions of reads) |
| Availability need | Business hours is fine | High (but apps must tolerate outage, §13.5) |
| Contains | Apps, channels, releases, package sets, lifecycle | Per app/platform/channel: min supported build, latest build, messages, grace periods |
| Written by | Humans (PR) + CD bots | Release managers / `hts-policy` CLI (with approval) |
| Exposure | Private (GitHub) | Public endpoint (read-only, signed responses) |

They are linked only by tooling: `hts-policy` reads the registry to *propose* a policy change; a human approves; the change is written to the policy service (§13.7).

---

## 9. Dependency Update Automation

### 9.1 Build vs. reuse [RECOMMENDED]

| Option | Creates pub update PRs | Private Cloudsmith registry | Triggered instantly by a release | Grouping, rebase, dedupe, automerge rules | Effort |
|---|---|---|---|---|---|
| **Renovate (self-hosted via GitHub Action)** | Yes (`pub` manager, `pubspec.yaml` + `pubspec.lock`) | Yes (custom registry + `hostRules` token) | **Yes**: the fan-out workflow runs it on the affected repos | Yes, mature | Config + ~100-line fan-out |
| Dependabot | Yes (`package-ecosystem: pub`, `pub-repository` private registry) | Yes | **No**: schedule only (daily at best); cannot be targeted per release | Basic grouping | Config only |
| Custom bot (GitHub App + script) | Yes, if written | Yes | Yes | Must be written: branch reuse, conflict handling, closing stale PRs… | Several weeks + maintenance |

**Decision:** Renovate for creating PRs, plus a small HTS **fan-out workflow** that decides *which* repositories to run it on. This meets every step listed in the brief without writing a PR bot. A custom-script fallback is documented in §9.4 for cases Renovate cannot handle, and to show exactly what happens under the hood. **[ASSUMPTION — confirm in the spike that Renovate reads the `hosted:` URL of each dependency and authenticates with the `hostRules` token below.]**

### 9.2 End-to-end automation flow

1. `release-publish.yml` publishes `hts_auth 1.2.1` (and any other package released in the same run) and sends **one** `repository_dispatch` event `hts-package-released` whose payload lists every released `{package, version}` to the `fan-out.yml` workflow. Release metadata such as severity and changelog links are read from the package tags and GitHub Releases.
2. **Find affected apps:** fan-out reads `hts_apps_registry/index/packages.json` → `development` map for `hts_auth` (direct **and** transitive users) → filters `lifecycle in (active, maintenance)` and `update_automation.enabled: true`.
3. **Classify each app:** compare the app's current constraint on `hts_auth` (read from its `pubspec.yaml`) with `1.2.1`:
   - allowed by constraint (e.g. `^1.2.0`) → *in-range update* (lock file only);
   - not allowed (e.g. `2.0.0` vs `^1.2.0`) → *major update* (constraint change);
   - app pins an exact version (`1.2.0`) → treat as constraint change, flag for review.
4. **Run Renovate** once with `RENOVATE_REPOSITORIES` = the affected repos and a package rule limiting this run to `hts_auth` (so the release does not cause a burst of unrelated updates).
5. Renovate, per repository: creates or **reuses** the branch of group "HTS platform packages", updates `pubspec.yaml` if needed and regenerates `pubspec.lock`, pushes, and opens or updates the PR with release notes.
6. The app's own CI runs on the PR (§11.1). The fan-out job posts a summary (Slack/Teams/GitHub issue): which PRs were opened, which apps were skipped and why.

### 9.3 Renovate configuration

Shared preset stored in a central repo (`hts-org/renovate-config`), extended by each app:

```json5
// hts-org/renovate-config/default.json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "enabledManagers": ["pub", "github-actions"],
  "timezone": "Africa/Cairo",
  "prConcurrentLimit": 5,
  "labels": ["dependencies"],
  "hostRules": [
    {
      "matchHost": "dart.cloudsmith.io",
      "token": "{{ secrets.CLOUDSMITH_READ_TOKEN }}"
    }
  ],
  "packageRules": [
    {
      "description": "HTS packages: one rolling PR per app for non-major updates",
      "matchManagers": ["pub"],
      "matchPackageNames": ["/^hts_/"],
      "groupName": "HTS platform packages",
      "commitMessagePrefix": "chore(deps):",
      "addLabels": ["hts-platform"],
      "reviewers": ["team:mobile-leads"],
      "prBodyNotes": [
        "Released by the HTS Standard Model. Migration notes: see the package CHANGELOG.",
        "Merging this PR does NOT update users. A release of this app is required (§11.3)."
      ]
    },
    {
      "description": "HTS majors need a human: never automerge, add the breaking label",
      "matchPackageNames": ["/^hts_/"],
      "matchUpdateTypes": ["major"],
      "addLabels": ["breaking-change"],
      "automerge": false
    },
    {
      "description": "Third-party packages: weekly, grouped, outside the release fan-out",
      "matchManagers": ["pub"],
      "matchPackageNames": ["!/^hts_/"],
      "schedule": ["before 6am on monday"],
      "groupName": "third-party pub dependencies"
    }
  ]
}
```

```json
// app_a/renovate.json
{ "extends": ["github>hts-org/renovate-config"] }
```

Fan-out workflow (in `hts_standard_model` or a dedicated `hts-platform-automation` repo):

```yaml
# .github/workflows/fan-out.yml
# Payload from release-publish.yml:
#   client_payload.release    = [{"package":"hts_auth","version":"1.2.1"}, …]  (JSON string)
#   client_payload.release_id = run id of the publish workflow
name: Fan-out package release
on:
  repository_dispatch:
    types: [hts-package-released]
  workflow_dispatch:
    inputs:
      release:
        description: 'JSON list, e.g. [{"package":"hts_auth","version":"1.2.1"}]'
        required: true

concurrency:                       # releases are fanned out one after another, never in parallel
  group: fan-out
  cancel-in-progress: false

jobs:
  fan-out:
    runs-on: ubuntu-latest
    steps:
      - id: app-token
        uses: actions/create-github-app-token@v1          # pin by SHA in production
        with:
          app-id: ${{ vars.HTS_AUTOMATION_APP_ID }}
          private-key: ${{ secrets.HTS_AUTOMATION_APP_KEY }}
          owner: hts-org

      - name: Find affected apps
        id: affected
        env:
          GH_TOKEN: ${{ steps.app-token.outputs.token }}
          RELEASE: ${{ github.event.client_payload.release || inputs.release }}
        run: |
          PKGS=$(jq -r '[.[].package] | join(" ")' <<<"$RELEASE")
          echo "packages=$(jq -c '[.[].package]' <<<"$RELEASE")" >> "$GITHUB_OUTPUT"
          gh api repos/hts-org/hts_apps_registry/contents/index/packages.json \
            -H "Accept: application/vnd.github.raw" > packages.json
          APPS=$(for p in $PKGS; do
                   jq -r --arg p "$p" '.packages[$p].development // {} | keys[]' packages.json
                 done | sort -u)
          REPOS=$(for app in $APPS; do
                    gh api repos/hts-org/hts_apps_registry/contents/apps/$app.yaml \
                      -H "Accept: application/vnd.github.raw" \
                    | yq -r 'select(.lifecycle != "archived" and .lifecycle != "deprecated"
                             and .update_automation.enabled == true) | .repository'
                  done | paste -sd, -)
          echo "repos=$REPOS" >> "$GITHUB_OUTPUT"
          echo "Released: $PKGS → affected repos: ${REPOS:-none}"

      - name: Run Renovate on affected repos, for the released packages only
        if: steps.affected.outputs.repos != ''
        uses: renovatebot/github-action@v43                 # pin by SHA in production
        env:
          RENOVATE_REPOSITORIES: ${{ steps.affected.outputs.repos }}
          RENOVATE_PLATFORM_COMMIT: "true"
          RENOVATE_SECRETS: '{"CLOUDSMITH_READ_TOKEN":"${{ secrets.CLOUDSMITH_READ_TOKEN }}"}'
          RENOVATE_FORCE: >-
            {"packageRules":[{"matchPackageNames":["*"],"enabled":false},
             {"matchPackageNames":${{ steps.affected.outputs.packages }},"enabled":true,
              "groupName":"HTS platform packages"}]}
        with:
          token: ${{ steps.app-token.outputs.token }}
```

The `RENOVATE_FORCE` override restricts this run to the packages just released and groups them into one PR per app (so `hts_core 1.5.0` + `hts_auth 1.3.0` that needs it arrive together and resolve together). This prevents unrelated upgrades. Routine (third-party) updates continue on Renovate's normal schedule (a nightly job running the same action over all repos).

### 9.4 What the update does to the lock file (custom fallback and verification)

Renovate performs the equivalent of the following. HTS also uses this script in the fallback path (`update-hts-dep.sh`) and, in every case, the app CI's verification step (§11.1) checks the result.

```bash
#!/usr/bin/env bash
# usage: update-hts-dep.sh hts_auth 1.2.1
set -euo pipefail
PKG=$1; TARGET=$2
git switch -c "hts-deps/${PKG}-${TARGET}" || git switch "hts-deps/${PKG}-${TARGET}"

BEFORE=$(yq -r ".packages.${PKG}.version" pubspec.lock)

# 1) Try an in-range update that ONLY unlocks this package (+ its deps if required)
#    (--unlock-transitive needs a recent Dart SDK; without it, pub unlocks only $PKG)
flutter pub upgrade "$PKG" --unlock-transitive

AFTER=$(yq -r ".packages.${PKG}.version" pubspec.lock)
if [ "$AFTER" != "$TARGET" ]; then
  # 2) Constraint does not allow it (e.g. major). Change the constraint explicitly.
  echo "In-range upgrade gave $AFTER, wanted $TARGET → changing constraint"
  flutter pub add "${PKG}@{hosted: https://dart.cloudsmith.io/hts/hts-dart/, version: ^${TARGET}}" || {
      echo "::error::Resolution failed for ${PKG} ${TARGET}"; exit 3; }
  AFTER=$(yq -r ".packages.${PKG}.version" pubspec.lock)
fi

[ "$AFTER" = "$TARGET" ] || { echo "::error::Resolved $AFTER, expected $TARGET"; exit 4; }

# 3) Guard: no OTHER direct dependency may change in this PR
CHANGED=$(dart run tool/lock_diff.dart --base origin/main --head HEAD --direct-only)
ALLOWED="$PKG"
for p in $CHANGED; do
  [[ " $ALLOWED " == *" $p "* ]] || { echo "::warning::Unexpected direct change: $p"; }
done

echo "Updated ${PKG}: ${BEFORE} → ${AFTER}"
```

**How unrelated upgrades are avoided [REQUIRED]:**

- Never run a bare `flutter pub upgrade` (it upgrades *everything* within constraints). Always name the package.
- `--unlock-transitive` unlocks only the named package's own dependencies when needed. Pub keeps everything else at the locked version.
- A **lock-diff check** (`tool/lock_diff.dart`, ~60 lines: parse both lock files, list packages whose version changed) runs in app CI on every `hts-deps`/Renovate PR and fails (or labels for review) if a direct dependency other than the target changed. Transitive changes required by the new `hts_auth` are listed in the PR description for the reviewer.

### 9.5 Edge cases

| Case | Detection | Handling |
|---|---|---|
| Constraint does not allow the new version (major) | Renovate update type `major`; script step 2 | PR gets `breaking-change` label, migration notes from CHANGELOG, never automerged; owners assigned; due date from support window (§5.7). |
| Resolution fails (another dependency conflicts) | Renovate reports "artifact update failed" / script exit 3 | PR (or an issue) is opened anyway with the resolver error. Typical fix: a coordinated release of another `hts_*` package, or a third-party upgrade. Fan-out summary lists it as **blocked**. |
| Incompatible API change shipped as minor/patch (a mistake) | App CI fails (analyze/test) | PR stays red. Platform team is notified (§10.6 should have caught it). Fix forward with a new patch that restores compatibility; mark the bad version retracted. |
| App no longer maintained | `lifecycle: deprecated/archived` or `update_automation.enabled: false` | Skipped. Fan-out summary lists skipped apps. For **security** releases, an issue is still opened for the owner and the security exposure report includes the app. |
| Several releases close together (`hts_auth 1.2.1` then `1.2.2` an hour later) | Stable Renovate group "HTS platform packages" = one branch per app | Renovate updates the **existing** open PR to the newer versions (no duplicate PRs). The fan-out concurrency group queues the second run. Majors are split into their own PR (`separateMajorMinor`, Renovate default) so a breaking change never blocks a patch. |
| Several *different* packages released together (`hts_core` 1.5.0 + `hts_auth` 1.3.0 that requires it) | Release workflow publishes both in one run | Release workflow sends **one** dispatch containing both; Renovate group "HTS platform packages" puts both in one PR per app, which resolves together. |
| Duplicate or conflicting PRs (human opened one too) | Renovate checks for existing branches/PRs | Renovate skips or rebases. Policy: humans don't open manual `hts_*` bumps; if they do, Renovate's PR is closed as duplicate. |
| App's `main` changed `pubspec.lock` meanwhile | Merge conflict | Renovate rebases its branch automatically (`rebaseWhen: auto`). |

### 9.6 Merge policy and auto-merge [RECOMMENDED]

Auto-merge is **not** decided by SemVer labels alone. **[CORRECTION]** An HTS update PR may auto-merge only if **all** are true:

1. Update type is patch (or minor, if the app owner opted in), **and** the package release is not marked `severity: breaking`.
2. The app has `update_automation.automerge_patch: true` in the registry (opt-in per app).
3. All required CI checks pass, including the lock-diff guard (only the target `hts_*` changed among direct dependencies) and the API-diff verdict published with the package release (§10.6).
4. The app's test suite meets a minimum (e.g. ≥ 1 integration smoke test on the auth flow if the package is `hts_auth`).
5. Merging does not trigger a production release by itself (§11.3: production promotion stays a separate, approved step).

Everything else needs one approving review from the app's CODEOWNERS.

### 9.7 Unmaintained apps and lifecycle

- `maintenance` apps receive only security patches (Renovate rule: `hts_*` patch only).
- `deprecated` apps receive nothing automatically; security releases open an issue.
- `archived` apps are excluded from every report except the security exposure report, so HTS knows which installed builds still contain the vulnerable version.

---

## 10. Standard Model CI/CD

Three workflows with strictly separate responsibilities **[REQUIRED]**:

| Workflow | Trigger | Responsibility | May change versions? | May publish? |
|---|---|---|---|---|
| `platform-ci.yml` | Pull request to `main` | Validate the change | **No** | **No** |
| `release-prepare.yml` | Manual (`workflow_dispatch`) or schedule | Compute next versions + changelogs, open the **Release PR** | Yes, *in a PR* | No |
| `release-publish.yml` | Push to `main` (merge of the Release PR) | Tag, publish to Cloudsmith, verify, notify | No (reads them) | **Yes**, only after an approved Release PR |

### 10.1 Developer flow

```bash
git switch -c fix/auth-refresh-race
# edit packages/hts_auth/...
melos run analyze && melos exec --scope=hts_auth -- flutter test
git commit -m "fix(hts_auth): serialize token refresh to avoid double refresh"
git push -u origin fix/auth-refresh-race
gh pr create --fill
```

### 10.2 Pull request CI (`platform-ci.yml`)

```yaml
name: Platform CI
on:
  pull_request:
    branches: [main]
concurrency:
  group: platform-ci-${{ github.event.pull_request.number }}
  cancel-in-progress: true                    # a new push cancels the old run
permissions:
  contents: read
  pull-requests: write                        # for the summary comment only

jobs:
  validate:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }              # full history: needed for diff vs main and tags

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: 3.47.7             # same pinned version as the team uses
          channel: stable
          cache: true

      - name: Registry auth (read)
        env: { CLOUDSMITH_READ_TOKEN: "${{ secrets.CLOUDSMITH_READ_TOKEN }}" }
        run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN

      - name: Bootstrap workspace
        run: |
          dart pub global activate melos 8.10.1
          melos bootstrap                      # one pub get for the whole workspace, links members

      - name: Detect changed packages (+ dependents)
        id: changed
        run: |
          BASE=origin/${{ github.base_ref }}
          melos list --diff=$BASE --include-dependents --json > changed.json
          echo "scope=$(jq -r '[.[].name] | join(",")' changed.json)" >> "$GITHUB_OUTPUT"
          echo "Changed or affected: $(jq -r '[.[].name] | join(", ")' changed.json)"

      - name: Format
        run: dart format --output=none --set-exit-if-changed .

      - name: Dependency layer rules
        run: dart run tool/check_layers.dart

      - name: Analyze (changed + dependents)
        if: steps.changed.outputs.scope != ''
        run: melos exec --diff=origin/${{ github.base_ref }} --include-dependents -- flutter analyze --fatal-infos

      - name: Test (changed + dependents)
        if: steps.changed.outputs.scope != ''
        run: melos exec --diff=origin/${{ github.base_ref }} --include-dependents --dir-exists=test -- flutter test --coverage

      - name: Publish dry-run (changed packages)
        if: steps.changed.outputs.scope != ''
        run: melos exec --diff=origin/${{ github.base_ref }} --no-private -- dart pub publish --dry-run

      - name: Public API diff (breaking change detector)
        if: steps.changed.outputs.scope != ''
        run: ./tool/api_diff.sh "${{ steps.changed.outputs.scope }}"   # §10.6

      - name: Commit message lint (Conventional Commits)
        uses: wagoid/commitlint-github-action@v6

  showcase-build:                              # proves packages still build together in an app
    needs: validate
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 3.47.7, cache: true }
      - env: { CLOUDSMITH_READ_TOKEN: "${{ secrets.CLOUDSMITH_READ_TOKEN }}" }
        run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN
      - run: dart pub global activate melos 8.10.1 && melos bootstrap
      - run: cd apps/hts_showcase && flutter build apk --debug --dart-define-from-file=config/dev.json
```

**Step-by-step explanation**

| Step | What happens inside | Why |
|---|---|---|
| Checkout with `fetch-depth: 0` | Full Git history and tags | Diff against `main`; Melos needs tags to know last versions |
| Flutter setup | Installs and caches the pinned SDK | Same SDK everywhere avoids "works on my machine" |
| Registry auth | Read token for third-party `hts_*` dependencies (if a member depends on a published version not in the workspace) | Fails fast on auth problems |
| `melos bootstrap` | Runs one `pub get` at the workspace root; members resolve to each other locally (§5.5) | Validates the *combination* of the changed packages |
| Changed package detection | `--diff=origin/main` = packages with files changed in this PR; `--include-dependents` adds packages that depend on them (e.g. `hts_core` changed → also test `hts_net`, `hts_auth`, …) | Speed (only test what is affected) **and** safety (dependents are tested). **Not** based on commit messages. |
| Format / analyze / layers | Style, static analysis with infos as errors, dependency rules | Uniform quality; prevents cycles |
| Tests | Unit + widget tests of changed packages and dependents, with coverage | Behaviour |
| Publish dry-run | Validates that each changed package *could* be published (pubspec, files, size) | Avoids release-day surprises |
| API diff | Compares the public API with the last released version | Detects undeclared breaking changes |
| Commit lint | Rejects messages not following Conventional Commits | Versioning input quality |
| Showcase build | Builds the internal demo app with all packages | Catches integration/build issues (Gradle, plugins) that unit tests miss |

**Integration tests [RECOMMENDED]:** native-heavy packages (`hts_camera`, `hts_location`, `hts_biometric`) get `integration_test/` suites run on an Android emulator job (`reactivecircus/android-emulator-runner`) **nightly and before release**, not on every PR (slow and flaky on hosted runners). Firebase Test Lab is an optional upgrade for real devices.

### 10.3 Conventional Commits and SemVer

| Commit | Melos proposes | Example |
|---|---|---|
| `fix(hts_auth): resolve login issue` | patch | 1.2.0 → 1.2.1 |
| `feat(hts_auth): add biometric authentication` | minor | 1.2.1 → 1.3.0 |
| `feat(hts_auth)!: redesign authentication API` or a footer `BREAKING CHANGE: …` | major | 1.3.0 → 2.0.0 |
| `chore:`, `docs:`, `test:`, `refactor:` | none (no release) unless combined with the above | — |

**Which package a commit belongs to is decided by the files it touches,** not by the scope in the message. The scope is for humans and changelogs. A commit touching two packages counts for both.

**Limitations [REQUIRED to understand]:**

- A developer can label a breaking change as `fix:`. The API diff (§10.6) and review catch the most common cases, but **behavioural** breaking changes (same signature, different meaning) are invisible to tools. The Release PR review is where an engineer confirms each bump.
- Squash merges: the PR title becomes the commit message, so the **PR title must be a Conventional Commit** (enforced by a PR-title lint check). [RECOMMENDED: squash merge only.]
- Dependent bumps: when `hts_core` releases a major, dependents are bumped by Melos even if their code did not change; review whether they also need a major (if `hts_core` types appear in their public API, yes).

### 10.4 Release preparation — the Release PR (`release-prepare.yml`)

Why a Release PR instead of versioning on every merge:

- Versions and changelogs are reviewed by a human before anything is published.
- Several merged fixes can be released together (fewer app update PRs).
- PR validation stays read-only (brief's requirement).

```yaml
name: Prepare release
on:
  workflow_dispatch:
    inputs:
      packages:
        description: "Optional comma-separated scope, e.g. hts_auth,hts_core (empty = all changed)"
        required: false
      prerelease:
        description: "Create prerelease versions (-dev.N)"
        type: boolean
        default: false
permissions:
  contents: write
  pull-requests: write

jobs:
  prepare:
    runs-on: ubuntu-latest
    steps:
      - id: app-token
        uses: actions/create-github-app-token@v1
        with:
          app-id: ${{ vars.HTS_AUTOMATION_APP_ID }}
          private-key: ${{ secrets.HTS_AUTOMATION_APP_KEY }}
      - uses: actions/checkout@v4
        with: { fetch-depth: 0, token: "${{ steps.app-token.outputs.token }}" }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 3.47.7, cache: true }
      - run: dart pub global activate melos 8.10.1 && melos bootstrap
      - name: Compute versions and changelogs (no commit, no tag)
        run: |
          ARGS="--yes --no-git-commit-version --no-git-tag-version"
          [ -n "${{ inputs.packages }}" ] && ARGS="$ARGS --scope=${{ inputs.packages }}"
          [ "${{ inputs.prerelease }}" = "true" ] && ARGS="$ARGS --prerelease"
          melos version $ARGS
          git diff --stat
      - name: Open / update the Release PR
        uses: peter-evans/create-pull-request@v7
        with:
          token: ${{ steps.app-token.outputs.token }}
          branch: release/next
          title: "chore(release): publish packages"
          body-path: CHANGELOG.md        # or a generated summary of new versions
          labels: release
```

The Release PR shows, for each package: old → new version, the generated CHANGELOG section, and the API-diff verdict. Reviewers can:
- edit CHANGELOG text and add migration notes;
- override a bump by re-running with `--manual-version=hts_auth:major` (Melos option);
- remove a package from the release by re-running with a narrower scope.

Required approvals for the Release PR: **2** (one from the platform team, one owner of each released package via CODEOWNERS).

### 10.5 Release publishing (`release-publish.yml`)

```yaml
name: Publish released packages
on:
  push:
    branches: [main]
    paths: ["packages/*/pubspec.yaml"]       # only when a version may have changed
concurrency:
  group: release-publish                      # never two publishes at the same time
  cancel-in-progress: false
permissions:
  contents: write                             # tags + GitHub releases

jobs:
  publish:
    runs-on: ubuntu-latest
    environment: package-release              # holds CLOUDSMITH_PUBLISH_TOKEN; deployment branch: main only
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 3.47.7, cache: true }
      - env:
          CLOUDSMITH_PUBLISH_TOKEN: ${{ secrets.CLOUDSMITH_PUBLISH_TOKEN }}
        run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_PUBLISH_TOKEN
      - run: dart pub global activate melos 8.10.1 && melos bootstrap

      - name: Publish every package whose version has no tag yet (idempotent)
        id: publish
        env:
          CLOUDSMITH_PUBLISH_TOKEN: ${{ secrets.CLOUDSMITH_PUBLISH_TOKEN }}
          GH_TOKEN: ${{ github.token }}
        run: |
          released='[]'
          git config user.name  "hts-release-bot"
          git config user.email "release-bot@users.noreply.github.com"
          # Publish in dependency order: layer 0 first (tool/layers.yaml, §5.4).
          for name in $(yq -r '.layers | to_entries | sort_by(.key) | .[].value[]' tool/layers.yaml); do
            dir="packages/$name"
            name=$(yq -r .name "$dir/pubspec.yaml"); version=$(yq -r .version "$dir/pubspec.yaml")
            tag="${name}-v${version}"
            if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
              echo "= $tag already released"; continue
            fi
            if ./tool/verify_published.sh "$name" "$version"; then
              echo "= $name $version already in Cloudsmith (previous run failed after publish) → tagging only"
            else
              (cd "$dir" && dart pub publish --dry-run)
              for attempt in 1 2 3; do
                (cd "$dir" && dart pub publish --force) && break
                [ $attempt = 3 ] && { echo "::error::publish failed: $name $version"; exit 1; }
                sleep $((attempt * 20))
              done
              ./tool/verify_published.sh "$name" "$version" --wait 120
            fi
            git tag -a "$tag" -m "$name $version"
            git push origin "$tag"
            gh release create "$tag" --title "$name $version" \
              --notes "$(awk "/^## $version/{f=1;next} /^## /{f=0} f" "$dir/CHANGELOG.md")"
            released=$(jq -c --arg n "$name" --arg v "$version" '. + [{package:$n,version:$v}]' <<<"$released")
          done
          echo "released=$released" >> "$GITHUB_OUTPUT"

      - name: Notify fan-out (one event for the whole release)
        if: steps.publish.outputs.released != '[]'
        env:
          GH_TOKEN: ${{ secrets.HTS_AUTOMATION_DISPATCH_TOKEN }}
        run: |
          gh api repos/hts-org/hts_standard_model/dispatches \
            -f event_type=hts-package-released \
            -F client_payload[release]="${{ steps.publish.outputs.released }}" \
            -F client_payload[release_id]="${{ github.run_id }}"
```

`tool/verify_published.sh` asks the registry for the package's version list (`GET https://dart.cloudsmith.io/hts/hts-dart/api/packages/<name>` with the bearer token — the standard pub hosted-repository API) and checks the version is present, optionally polling until it is.

**Failure handling**

| Failure | Effect | Recovery |
|---|---|---|
| Dry-run fails | Nothing published, no tag | Fix in a new PR; the next push re-runs. |
| Publish fails after retries | Package not visible, no tag | Re-run the workflow; idempotency skips packages already done. |
| Published but tagging failed | Version visible, no tag | Re-run: `verify_published.sh` sees it and only tags. |
| One package of several fails | Earlier ones are published and tagged (topological order ensures dependencies first) | Fix and re-run; dispatch includes only newly released ones. |
| Fan-out dispatch fails | Packages released, apps not notified | Manual `workflow_dispatch` of `fan-out.yml`; nightly Renovate also picks up the new version. |

**Rollback limitations [REQUIRED to understand]:** a published version cannot be "unpublished" safely (apps may already have it in a lock file). Rollback means **publishing a new patch** that reverts the change (`1.2.2` = `1.2.0` behaviour), then letting the normal fan-out update apps. If the bad version is dangerous, the policy tooling also marks it unsafe (§13.7) so apps that shipped it are pushed to a newer build once one exists.

### 10.6 Breaking-change detection

`tool/api_diff.sh` uses **dart_apitool** (open source) to compare the public API of each changed package against its last released tag:

```bash
#!/usr/bin/env bash
set -euo pipefail
dart pub global activate dart_apitool
for pkg in ${1//,/ }; do
  last_tag=$(git tag --list "${pkg}-v*" --sort=-v:refname | head -1)
  [ -z "$last_tag" ] && { echo "$pkg: first release, skipping"; continue; }
  rm -rf /tmp/old && git worktree add -f /tmp/old "$last_tag" >/dev/null
  dart-apitool diff --old /tmp/old/packages/$pkg --new packages/$pkg \
    --version-check-mode=none --ignore-prerelease \
    | tee "api-diff-$pkg.txt"
  git worktree remove --force /tmp/old
done
```

The CI step posts the report on the PR. If the diff reports a breaking change and no commit in the PR is marked `!`/`BREAKING CHANGE`, the check fails with "breaking change not declared". **[ASSUMPTION — confirm dart_apitool CLI flags with the pinned version in the spike.]**

### 10.7 Branch protection and PR rules (repository settings)

| Setting (rulesets on `main`) | Value |
|---|---|
| Require a pull request before merging | On; **1** approval for normal PRs, **2** for Release PRs (label `release` + CODEOWNERS) |
| Require review from Code Owners | On (`/packages/hts_auth/ @hts-org/auth-owners`, …) |
| Dismiss stale approvals on new commits | On |
| Required status checks | `validate`, `showcase-build`, `commitlint`, `pr-title` |
| Require branches to be up to date | On |
| Require linear history / squash only | On |
| Block force pushes and deletions | On |
| Restrict who can push to `main` | Nobody directly; the release bot only through PRs |
| Tag protection (`hts_*-v*`) | Only the release workflow identity may create tags |
| Environment `package-release` | Deployment branches: `main` only. (Required reviewers on environments need GitHub Enterprise for private repos; on Team the Release PR approvals are the gate.) |

---

## 11. Application CI/CD

Application pipelines are **independent** of the Platform pipelines **[REQUIRED]**. They never call Platform CI, never publish packages, and can run (or fail) without affecting any other app. The only inputs they take from the platform are published packages (via Cloudsmith) and update PRs (via Renovate).

To avoid copying the same YAML into 20 repos, HTS keeps **reusable workflows** in `hts-org/hts-workflows` and each app calls them:

```yaml
# app_a/.github/workflows/app-ci.yml
name: App CI
on: { pull_request: { branches: [main] } }
jobs:
  ci:
    uses: hts-org/hts-workflows/.github/workflows/flutter-app-ci.yml@v1
    with:
      flutter-version: 3.47.7
      env-file: config/stage.json
    secrets: inherit
```

### 11.1 Pull request CI (including dependency-update PRs)

```yaml
# hts-org/hts-workflows/.github/workflows/flutter-app-ci.yml
name: Flutter app CI (reusable)
on:
  workflow_call:
    inputs:
      flutter-version: { type: string, required: true }
      env-file:        { type: string, default: config/stage.json }
jobs:
  ci:
    runs-on: ubuntu-latest
    timeout-minutes: 40
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: "${{ inputs.flutter-version }}", cache: true }

      - name: Registry auth
        env: { CLOUDSMITH_READ_TOKEN: "${{ secrets.CLOUDSMITH_READ_TOKEN }}" }
        run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN

      - name: Guard — no local overrides committed
        run: test ! -f pubspec_overrides.yaml || { echo "::error::pubspec_overrides.yaml must not be committed"; exit 1; }

      - name: Resolve exactly what the lock file says
        run: flutter pub get --enforce-lockfile      # fails if pubspec.lock is stale or inconsistent

      - name: Lock diff report (what changed vs main)
        run: dart run hts_tools:lock_diff --base origin/main --head HEAD --markdown >> "$GITHUB_STEP_SUMMARY"

      - name: Guard — update PRs change only HTS packages
        if: startsWith(github.head_ref, 'renovate/')
        run: dart run hts_tools:lock_diff --base origin/main --head HEAD --fail-on-unexpected-direct --allow '^hts_'

      - name: Generate App Manifest (CI flavour)
        run: dart run hts_tools:gen_manifest --app-id "$(yq -r .app_id hts-app.yaml)" --build-number 0 --flavor ci

      - run: dart format --output=none --set-exit-if-changed lib test
      - run: flutter analyze --fatal-infos
      - run: flutter test --coverage
      - name: Dependency vulnerability scan (OSV)
        uses: google/osv-scanner-action/osv-scanner-action@v2
        with: { scan-args: "--lockfile=pubspec.lock" }
      - name: Build validation (release mode, no signing)
        run: flutter build apk --release --dart-define-from-file=${{ inputs.env-file }} --target-platform android-arm64
```

| Check | Purpose for a dependency-update PR |
|---|---|
| `--enforce-lockfile` | Proves the PR's `pubspec.lock` is complete and consistent with `pubspec.yaml`; no silent re-resolution in CI. |
| Lock diff + guard | Shows exactly which versions changed; fails if an unrelated direct dependency moved (§9.4). |
| Analyze | Catches API breaks (removed/renamed members) and deprecations introduced by the new package. |
| Unit/widget tests | App behaviour on top of the new package. |
| OSV scan | Known vulnerabilities in third-party dependencies pulled in transitively. |
| Release build | Catches Gradle/plugin/minSdk/R8 problems that only appear in release mode. |
| Integration smoke tests [RECOMMENDED for apps using `hts_auth`/`hts_camera`/`hts_location`] | Emulator job running `integration_test/smoke_test.dart` (login, one API call, one native feature). |

**If app CI fails on an update PR:** the PR stays open and unmerged; the app keeps building with the old version. Renovate posts the failure; the fan-out summary marks the app as **blocked**; the app owner is assigned. If the failure is caused by a package defect, the platform team fixes forward with a new patch, and Renovate updates the same PR. Nothing is ever released from a red PR. An app that remains blocked past the support window shows up in the registry's exposure report.

### 11.2 Merge rules

Same branch protection as §10.7 (required checks: `ci`; 1 CODEOWNERS approval unless the auto-merge conditions in §9.6 hold). Merging **does not** release to users.

### 11.3 Release CD

Two workflows: **build-and-upload** runs on every merge to `main` and goes to testers only; **promote** is a manual, approved step to production. This split means an auto-merged patch can never reach production users without a human decision.

```yaml
# app_a/.github/workflows/app-release.yml
name: App release
on:
  push:
    branches: [main]
    paths-ignore: [release/**]                     # promotion PRs do not trigger a new build
  workflow_dispatch: {}
concurrency:
  group: app-release-${{ github.repository }}       # one release at a time → monotonic build numbers
  cancel-in-progress: false
permissions: { contents: write, id-token: write }

jobs:
  build:
    runs-on: ubuntu-latest
    environment: app-build                          # holds signing secrets; main branch only
    timeout-minutes: 45
    outputs:
      build_number: ${{ steps.num.outputs.build }}
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 3.47.7, cache: true }
      - env: { CLOUDSMITH_READ_TOKEN: "${{ secrets.CLOUDSMITH_READ_TOKEN }}" }
        run: dart pub token add https://dart.cloudsmith.io/hts/hts-dart/ --env-var CLOUDSMITH_READ_TOKEN
      - run: flutter pub get --enforce-lockfile

      - id: app-token
        uses: actions/create-github-app-token@v1
        with:
          app-id: ${{ vars.HTS_REGISTRY_APP_ID }}
          private-key: ${{ secrets.HTS_REGISTRY_APP_KEY }}
          owner: hts-org
          repositories: hts_apps_registry

      - name: Next build number (from the registry, §7.4)
        id: num
        env: { GH_TOKEN: "${{ steps.app-token.outputs.token }}" }
        run: |
          APP=$(yq -r .app_id hts-app.yaml)
          LAST=$(gh api "repos/hts-org/hts_apps_registry/contents/releases/$APP/android-play" --jq '[.[].name|rtrimstr(".json")|tonumber]|max // 0' 2>/dev/null || echo 0)
          echo "build=$((LAST + 1))" >> "$GITHUB_OUTPUT"
          echo "version=$(yq -r '.version|split("+")[0]' pubspec.yaml)" >> "$GITHUB_OUTPUT"

      - name: Generate App Manifest from the resolved lock file (§12)
        run: |
          dart run hts_tools:gen_manifest \
            --app-id "$(yq -r .app_id hts-app.yaml)" \
            --build-number ${{ steps.num.outputs.build }} \
            --flavor prod --git-sha "$GITHUB_SHA"

      - name: Signing material (upload key)
        run: |
          echo "${{ secrets.ANDROID_UPLOAD_KEYSTORE_B64 }}" | base64 -d > android/upload.jks
          cat > android/key.properties <<EOF
          storeFile=../upload.jks
          storePassword=${{ secrets.ANDROID_UPLOAD_STORE_PASSWORD }}
          keyAlias=${{ secrets.ANDROID_UPLOAD_KEY_ALIAS }}
          keyPassword=${{ secrets.ANDROID_UPLOAD_KEY_PASSWORD }}
          EOF

      - name: Build AAB
        run: |
          flutter build appbundle --release \
            --build-name=${{ steps.num.outputs.version }} \
            --build-number=${{ steps.num.outputs.build }} \
            --dart-define-from-file=config/prod.json \
            --obfuscate --split-debug-info=build/symbols

      - name: Final validation
        run: |
          dart run hts_tools:verify_manifest --lockfile pubspec.lock \
            --expect-build ${{ steps.num.outputs.build }}           # manifest ↔ lock file ↔ build number
          rm -f android/upload.jks android/key.properties

      - name: Upload to Play — internal testing track
        uses: r0adkll/upload-google-play@v1                          # or fastlane supply
        with:
          serviceAccountJson: ${{ secrets.PLAY_SERVICE_ACCOUNT_JSON }}
          packageName: com.hts.fieldsales
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: internal
          status: completed
          mappingFile: build/app/outputs/mapping/release/mapping.txt

      - name: Record release in the Central Apps Registry (status = internal)
        env: { GH_TOKEN: "${{ steps.app-token.outputs.token }}" }
        run: |
          dart run hts_tools:release_record \
            --manifest build/hts_manifest.json \
            --channel android-play --status internal \
            --run "$GITHUB_WORKFLOW#$GITHUB_RUN_NUMBER" \
            --commit-to hts-org/hts_apps_registry               # idempotent: same build → same file

      - uses: actions/upload-artifact@v4
        with: { name: symbols-${{ steps.num.outputs.build }}, path: build/symbols, retention-days: 90 }
```

Promotion to production is approved through a **promotion PR**, not a manual button. GitHub Team does not offer environment required reviewers on private repositories, but CODEOWNERS-required PR reviews give the same control plus an audit trail. The release manager (or a bot) opens a PR changing one small file. `CODEOWNERS` makes release managers required reviewers for it, and merging the PR runs the promotion.

```yaml
# app_a/release/production.yaml — changed only through PRs; CODEOWNERS: @hts-org/release-managers
build: 57          # versionCode to promote (must exist on the internal track)
fraction: 0.2      # staged rollout fraction 0.01–1.0; 1.0 = complete
halt: false        # true halts the rollout
```

```yaml
# app_a/.github/workflows/promote.yml — runs when an approved promotion PR is merged
name: Promote to production
on:
  push:
    branches: [main]
    paths: [release/production.yaml]
concurrency: { group: promote-${{ github.repository }}, cancel-in-progress: false }
jobs:
  promote:
    runs-on: ubuntu-latest
    environment: production          # holds the Play service account; deployment branch: main only
    steps:
      - uses: actions/checkout@v4
      # Flutter setup, fastlane install and the registry GitHub App token are the
      # same as in app-release.yml (omitted here for brevity)
      - id: req
        run: |
          echo "build=$(yq -r .build release/production.yaml)"       >> "$GITHUB_OUTPUT"
          echo "fraction=$(yq -r .fraction release/production.yaml)" >> "$GITHUB_OUTPUT"
          echo "halt=$(yq -r .halt release/production.yaml)"         >> "$GITHUB_OUTPUT"
      - name: Promote / change rollout on Play
        env: { PLAY_JSON: "${{ secrets.PLAY_SERVICE_ACCOUNT_JSON }}" }
        run: |
          if [ "${{ steps.req.outputs.halt }}" = "true" ]; then
            fastlane supply --package_name com.hts.fieldsales --track production \
              --release_status halted --version_code ${{ steps.req.outputs.build }} --json_key_data "$PLAY_JSON"
          else
            fastlane supply --package_name com.hts.fieldsales \
              --track internal --track_promote_to production \
              --version_code ${{ steps.req.outputs.build }} \
              --rollout ${{ steps.req.outputs.fraction }} \
              --json_key_data "$PLAY_JSON"
          fi
      - name: Update registry status
        run: |
          STATUS=in_rollout
          [ "${{ steps.req.outputs.fraction }}" = "1.0" ] && STATUS=completed
          [ "${{ steps.req.outputs.halt }}" = "true" ] && STATUS=halted
          dart run hts_tools:release_record --update --build ${{ steps.req.outputs.build }} \
            --status $STATUS --fraction ${{ steps.req.outputs.fraction }} \
            --commit-to hts-org/hts_apps_registry
```

If HTS later moves to GitHub Enterprise, the same workflow can instead use `workflow_dispatch` with environment required reviewers.

**Ordered steps (matches the brief):**

| # | Step | Where |
|---|---|---|
| 1 | Release pipeline starts on merge to `main` | `app-release.yml` |
| 2 | Resolved versions read from `pubspec.lock` (`--enforce-lockfile`) | build job |
| 3 | App Manifest generated from the lock file | `gen_manifest` |
| 4 | App version from `pubspec.yaml`, build number from registry + 1 | `num` step |
| 5 | Environment/flavor selected (`config/prod.json`, flavor argument) | build step |
| 6 | Signing credentials from the `app-build` environment, deleted after use | signing step |
| 7 | AAB built (obfuscated, symbols split) | build step |
| 8 | Manifest/lock/build-number consistency verified | final validation |
| 9 | Uploaded to Play internal track (or HTS server, §13.8) | upload step |
| 10 | Release recorded in the registry (status `internal`), updated on each promotion | record steps |
| 11 | Update Policy raised **only after** status `completed` (100 % rollout) — never by this workflow | §13.7 |

### 11.4 Google Play tracks and staged rollout

| Track | Audience | Typical use in this pipeline |
|---|---|---|
| **Internal testing** | Up to 100 testers you list; available within minutes, minimal review | Every merge to `main` lands here automatically. QA and product check it. |
| **Closed testing** | Named tester lists / Google Groups; reviewed | Beta users, client UAT (user acceptance testing). Optional step. |
| **Open testing** | Anyone who opts in from the store | Rarely needed for HTS apps. |
| **Production** | All users | Via an approved promotion PR (`release/production.yaml` → `promote.yml`). |
| **Staged rollout** (production) | A random percentage of production users, increased over time; can be **halted** | Start at 10–20 %, watch crash-free rate and errors (Crashlytics/Sentry) for 24–48 h, then 50 %, 100 %. |

Policy rule **[REQUIRED]:** while a release is in staged rollout, users outside the fraction **cannot** get it from Play. Raising the minimum build at that moment blocks them with no way to update. The policy is raised only when the registry record says `completed` (100 %). The Play Developer API can be polled to confirm this, rather than trusting the workflow input alone.

Notes:
- New personal developer accounts on Play may need a closed test with a minimum number of testers for a period before production access. Organization accounts (which HTS should use) are not subject to that rule, but verify the current Play Console policy at account creation.
- **Play App Signing** is mandatory for AABs: Google holds the *app signing key*; HTS holds only the *upload key* (in CI secrets). A lost upload key can be reset through Play support; a lost app signing key cannot be, which is the main reason to let Google hold it.

### 11.5 Play vs. private APK release — what differs

| Aspect | Google Play | HTS private distribution |
|---|---|---|
| Artifact | AAB (Play generates device-specific APKs) | Universal or per-ABI **APK** signed by HTS |
| Signing | Upload key in CI; app signing key at Google | **App signing key in HTS custody** (HSM/KMS or offline + CI secret). Loss = users must uninstall/reinstall. |
| Review | Google review (hours–days) | None (HTS QA is the only gate) |
| Rollout | Built-in staged rollout, halt | HTS must implement (policy `rollout` field, §13.2) |
| Update UX | Play in-app update (immediate/flexible) | App downloads APK, verifies hash/signature, opens system installer (§13.8) |
| Device requirements | Play Store present | "Install unknown apps" permission granted to the app |
| CD steps changed | Upload step + promote | Build APK → `apksigner verify` → SHA-256 → upload to storage → publish release metadata |
| Registry, manifest, policy | Same | Same |

---

## 12. App Manifest

### 12.1 Purpose and format

The App Manifest is a small, generated description of **this exact build**: which app, which version and build number, which flavor, which commit, and which `hts_*` package versions it contains. It is produced from `pubspec.lock` during the build, embedded in the binary, and also written as JSON for CI (registry record). It is **never edited by hand**.

```json
{
  "schema": 1,
  "appId": "app_a",
  "appVersion": "1.4.0",
  "buildNumber": 57,
  "flavor": "prod",
  "gitSha": "3f9c2e1b7a…",
  "builtAt": "2026-11-20T10:14:03Z",
  "flutterVersion": "3.47.7",
  "lockfileSha256": "b1e4…",
  "packages": {
    "hts_auth":   { "version": "1.2.1", "kind": "direct" },
    "hts_core":   { "version": "1.4.2", "kind": "transitive" },
    "hts_net":    { "version": "1.1.0", "kind": "direct" },
    "hts_update": { "version": "1.0.3", "kind": "direct" }
  }
}
```

### 12.2 Generation (`hts_tools:gen_manifest`)

`hts_tools` is a small dev-only package published from the Standard Model (add it to the list in §5.2) that holds the build tools apps share: `gen_manifest`, `verify_manifest`, `lock_diff`, `release_record`. Apps add it under `dev_dependencies`, so tool updates arrive through the same Renovate flow.

```dart
// packages/hts_tools/bin/gen_manifest.dart (simplified)
import 'dart:convert';
import 'dart:io';
import 'package:args/args.dart';
import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart';

void main(List<String> argv) {
  final args = (ArgParser()
        ..addOption('app-id', mandatory: true)
        ..addOption('build-number', mandatory: true)
        ..addOption('flavor', defaultsTo: 'dev')
        ..addOption('git-sha', defaultsTo: 'local'))
      .parse(argv);

  final lockText = File('pubspec.lock').readAsStringSync();
  final lock = loadYaml(lockText) as YamlMap;
  final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;

  final packages = <String, Map<String, String>>{};
  (lock['packages'] as YamlMap).forEach((name, info) {
    if ((name as String).startsWith('hts_')) {
      final dep = info['dependency'] as String;            // "direct main" | "direct dev" | "transitive"
      if (dep == 'direct dev') return;                     // dev tools are not in the binary
      packages[name] = {
        'version': info['version'] as String,
        'kind': dep.startsWith('direct') ? 'direct' : 'transitive',
      };
    }
  });

  final manifest = {
    'schema': 1,
    'appId': args['app-id'],
    'appVersion': (pubspec['version'] as String).split('+').first,
    'buildNumber': int.parse(args['build-number'] as String),
    'flavor': args['flavor'],
    'gitSha': args['git-sha'],
    'builtAt': DateTime.now().toUtc().toIso8601String(),
    'flutterVersion': Platform.environment['FLUTTER_VERSION'] ?? 'unknown',
    'lockfileSha256': sha256.convert(utf8.encode(lockText)).toString(),
    'packages': Map.fromEntries(packages.entries.toList()..sort((a, b) => a.key.compareTo(b.key))),
  };

  final json = const JsonEncoder.withIndent('  ').convert(manifest);
  Directory('build').createSync(recursive: true);
  File('build/hts_manifest.json').writeAsStringSync(json);         // for CI / registry
  Directory('lib/generated').createSync(recursive: true);
  File('lib/generated/hts_manifest.g.dart').writeAsStringSync('''
// GENERATED by hts_tools:gen_manifest — do not edit, do not commit.
import 'package:hts_update/hts_update.dart';

const HtsManifest htsManifest = HtsManifest.fromJsonString(r\'\'\'
$json
\'\'\');
''');
  stdout.writeln('App Manifest: ${packages.length} HTS packages, build ${manifest['buildNumber']}');
}
```

### 12.3 Including and reading it at runtime

- `lib/generated/` is in `.gitignore`. CI always generates it before `flutter build`. Developers run `dart run hts_tools:gen_manifest --app-id app_a --build-number 0` once (and after changing dependencies); the IDE run configurations include it as a "before launch" step. If it is missing, compilation fails with an obvious "file not found: hts_manifest.g.dart" message instead of silently shipping wrong data.
- A Dart constant (not an asset file) is used because it is compiled into the snapshot: it cannot be missing at runtime and cannot be swapped by editing the APK's assets without re-signing.

```dart
// app_a/lib/main.dart
import 'generated/hts_manifest.g.dart';

Future<void> main() => runHtsApp(
  manifest: htsManifest,
  modules: [CoreModule(), NetModule(), AuthModule(), UpdateModule()],
  home: (_) => const AppAHome(),
);
```

```dart
// packages/hts_update/lib/src/manifest.dart
class HtsManifest {
  const HtsManifest.fromJsonString(this._json);
  final String _json;

  Map<String, Object?> get _data => _cache ??= jsonDecode(_json) as Map<String, Object?>;
  static Map<String, Object?>? _cache;

  String get appId => _data['appId']! as String;
  String get appVersion => _data['appVersion']! as String;
  int get buildNumber => _data['buildNumber']! as int;
  String get flavor => _data['flavor']! as String;
  Map<String, String> get packages => {
        for (final e in (_data['packages']! as Map).entries)
          e.key as String: (e.value as Map)['version'] as String,
      };
}
```

### 12.4 Validating that the manifest matches the build

| Check | Where | Detects |
|---|---|---|
| `verify_manifest`: recompute lock file hash and package list; compare with `build/hts_manifest.json`; compare `buildNumber` with the `--build-number` passed to `flutter build` | Release CD, before upload | Stale manifest, manual edits, mismatched build number |
| Runtime: compare `htsManifest.buildNumber` with the OS-reported build (`package_info_plus` → `buildNumber`) | `hts_update` at start | Manifest from another build. On mismatch the OS value wins for policy, and a non-fatal error is reported to crash reporting. |
| Registry record built from the same JSON file | Release CD | Registry and binary cannot disagree |

### 12.5 Flavors and environments

The manifest carries `flavor` (`dev`, `stage`, `prod`). Policy requests include it, so staging builds can have their own (usually relaxed) policy. If an app ships *several* production flavors with different application IDs (white-label), each flavor is a separate `appId` in the registry and policy service.

### 12.6 Rule: package versions are not app versions

The manifest *describes* the build. The policy works on **app build numbers**. Package versions are used only by tooling to *choose* the build numbers (§13.7) and for diagnostics (e.g. "crashes in builds containing `hts_camera` 2.0.0"). Two apps can contain the same `hts_auth 1.2.1` at completely different app versions.

---

## 13. Runtime Update Policy & Force Update

### 13.1 Where the policy lives — options

| Option | How | Pros | Cons | Fit |
|---|---|---|---|---|
| **A. Static policy files on a CDN, managed in Git [RECOMMENDED start]** | Repo `hts_update_policies` holds `policies/<app>/<channel>.json`; on merge, CI validates, signs and uploads them to object storage behind a CDN (e.g. Cloudflare R2 + custom domain) | Every change is a reviewed PR with history (approval + audit for free); near-zero cost; extremely available; no server to run | Changes take ~1 min (CI) + CDN cache TTL; no per-user logic | Excellent for 2–20 apps |
| B. HTS backend endpoint | `GET /v1/update-policy?...` served by HTS backend from a DB | Dynamic logic (per tenant, per user group); same service can enforce 426 | A service to build, secure, scale, monitor; it must be more available than the apps | When HTS already runs a shared backend platform |
| C. Firebase Remote Config | Parameters per Firebase app, conditions per platform/version | No server; console UI; free quota (Spark: 100k fetches/day/project) | Approval/audit is weaker than PRs; one Firebase project per app or complex conditions; ties the update mechanism to Firebase; fetch throttling | Apps that already use Firebase and want zero backend |

Backend enforcement (§13.6) is needed in every option; it reads the same policy files (A) or table (B).

### 13.2 Policy schema

```json
{
  "schema": 1,
  "appId": "app_a",
  "platform": "android",
  "channel": "android-play",
  "environment": "prod",
  "policyVersion": 14,
  "issuedAt": "2026-11-24T09:00:00Z",

  "minimumSupportedBuild": 57,
  "blockedBuilds": [],
  "latestBuild": 57,
  "latestVersion": "1.4.0",
  "recommendedBelowBuild": 57,

  "mandatory": {
    "reason": "security",
    "graceUntil": "2026-11-26T09:00:00Z",
    "message": {
      "en": "This version has a security issue. Please update to continue.",
      "ar": "هذا الإصدار به مشكلة أمنية. يرجى التحديث للمتابعة."
    }
  },
  "recommended": {
    "remindAfterHours": 72,
    "message": { "en": "A new version is available.", "ar": "يتوفر إصدار جديد." }
  },

  "update": {
    "method": "play_in_app_immediate",
    "storeUrl": "https://play.google.com/store/apps/details?id=com.hts.fieldsales"
  },
  "rollout": null,
  "maxCacheAgeHours": 72,
  "offline": "allow_until_cache_expiry"
}
```

### 13.3 Which fields to support — evaluation

| Feature | Support? | Reason |
|---|---|---|
| Minimum supported app build | **Yes [REQUIRED]** | The core force-update rule. Build numbers, not version strings, because they are strictly increasing and unambiguous. |
| Latest available build / version | **Yes** | Drives "recommended update" and the message text. |
| Recommended (soft) update | **Yes** | Most updates should be soft; reserve mandatory for security/compatibility. |
| Mandatory update | **Yes** | Via `minimumSupportedBuild` / `blockedBuilds`. |
| Blocked specific builds | **Yes** | Kill a single bad build without raising the minimum for older, still-fine builds (rare, but valuable). |
| Minimum package versions evaluated on device | **No (tooling only)** | The device would need to understand SemVer ranges of many packages and the policy would duplicate registry knowledge. Instead `hts-policy` converts package rules into build numbers per app (§13.7). One rule format on devices, fewer bugs. |
| Rollout percentage | **Only for HTS private channel** | Play already does staged rollout. For the private channel, `rollout: {"fraction": 0.2, "salt": "57"}` lets the client decide deterministically (`hash(installId+salt) < fraction`) whether to *offer* the new build. Never used for mandatory rules. |
| Platform-specific | **Yes** | Separate files per platform/channel; Android and iOS release on different days. |
| Environment-specific | **Yes** | `environment` (flavor) so stage builds don't get production rules. |
| Grace period | **Yes** | `graceUntil`: before it, a mandatory update shows a dismissible countdown; after, blocks. Useful for non-emergency mandatory updates. |
| Offline behaviour | **Yes** | `maxCacheAgeHours` + `offline` mode (§13.5). |
| Signed policy | **[OPTIONAL]** | Ed25519 signature over the JSON, public key embedded in `hts_update`. Prevents a tampered cache or a hostile network from *disabling* a force update; HTTPS already covers most cases, and backend enforcement covers the rest. Recommended for apps with sensitive data. |

### 13.4 Start-up flow

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant A as Installed app (hts_update)
    participant C as Local cache
    participant P as Update Policy Service (CDN/API)
    participant S as Google Play / HTS distribution
    U->>A: Open app (splash)
    A->>A: Read embedded App Manifest (appId, build 55, flavor prod)
    A->>A: Cross-check build with OS package info
    A->>P: GET /policies/app_a/android-play.json (timeout 3 s)
    alt Policy received
        P-->>A: policy (min 57, latest 57, graceUntil …)
        A->>C: Save policy + fetch time
    else Network error / timeout
        A->>C: Load cached policy
        C-->>A: cached policy (age 20 h) or nothing
    end
    A->>A: decide(build 55, policy, now)
    alt OK
        A-->>U: Continue to app
    else Recommended
        A-->>U: Continue + "Update available" banner (dismissible)
    else Mandatory, within grace period
        A-->>U: Dialog with deadline: "Update now" / "Later"
    else Mandatory, blocked
        A-->>U: Full-screen Force Update (cannot be dismissed)
        U->>A: Tap "Update"
        A->>S: Play in-app update (immediate) or open store / HTS installer
        S-->>U: Install new build 57
        U->>A: Re-open app (new binary, manifest build 57)
        A->>P: GET policy → OK → continue
    end
```

Decision function (part of `hts_update`, fully unit-tested):

```dart
enum UpdateDecision { ok, recommended, mandatoryWithGrace, blocked }

UpdateDecision decide({
  required int build,
  required UpdatePolicy? policy,
  required DateTime now,
  required DateTime? policyFetchedAt,
}) {
  if (policy == null) return UpdateDecision.ok;                       // no policy ever seen: fail open
  final age = policyFetchedAt == null ? null : now.difference(policyFetchedAt);
  if (age != null && age > Duration(hours: policy.maxCacheAgeHours)) {
    return UpdateDecision.ok;                                         // stale cache: fail open (backend still enforces)
  }
  final unsupported = build < policy.minimumSupportedBuild || policy.blockedBuilds.contains(build);
  if (unsupported) {
    final grace = policy.mandatory?.graceUntil;
    return (grace != null && now.isBefore(grace))
        ? UpdateDecision.mandatoryWithGrace
        : UpdateDecision.blocked;
  }
  if (build < policy.recommendedBelowBuild) return UpdateDecision.recommended;
  return UpdateDecision.ok;
}
```

Performing the update on Android with Google Play (package `in_app_update`, which wraps the Play Core in-app updates API):

```dart
Future<void> performUpdate(UpdatePolicy policy) async {
  if (policy.update.method == UpdateMethod.playInAppImmediate) {
    final info = await InAppUpdate.checkForUpdate();
    if (info.updateAvailability == UpdateAvailability.updateAvailable &&
        info.immediateUpdateAllowed) {
      await InAppUpdate.performImmediateUpdate();   // full-screen Play flow, app restarts
      return;
    }
  }
  if (policy.update.method == UpdateMethod.htsInstaller) {
    await HtsApkInstaller.downloadVerifyAndInstall(policy);  // §13.8
    return;
  }
  await launchUrl(Uri.parse(policy.update.storeUrl), mode: LaunchMode.externalApplication);
}
```

If Play reports "no update available" although the policy says the build is unsupported, the user is on a build Play cannot replace yet (rollout not complete, or the device is incompatible with the new build). The app shows the store link plus a "Contact support" option and **reports the event**. These reports are the alarm that a policy was raised too early.

### 13.5 Network failure, cache and offline behaviour

| Situation | Behaviour [RECOMMENDED] |
|---|---|
| Policy fetch OK | Use it; cache it with fetch time. |
| Fetch fails, cache younger than `maxCacheAgeHours` | Use cached policy (a previously seen force update stays enforced offline). |
| Fetch fails, cache older or no cache | **Fail open**: let the user in, retry in the background on network change. The backend's 426 enforcement (§13.6) catches the user as soon as they actually use the server. |
| Fetch slow | Splash waits at most ~3 s, then continues using cache; the decision is re-evaluated when the response arrives (can still show the force screen). |
| App resumes after long background | Re-check if last check > 6 h. |
| Device clock wrong | Grace periods compare with server time from the response `Date` header when available. |

Fail-closed (block when the policy cannot be fetched) is **not** recommended: an outage of the policy CDN would lock out every user of every app. Apps with strict security needs may set `offline: "block_after_days": 7` to require a successful check at least weekly.

### 13.6 Security and backend-side enforcement

The client-side check is a **user-experience feature**, not a security control: a modified APK can skip it. Real enforcement is on the server:

- Every API request from `hts_net` carries headers `X-App-Id`, `X-App-Platform`, `X-App-Build`, `X-App-Flavor` (added by an interceptor from the manifest).
- An HTS backend middleware loads the same policy (cached for a few minutes) and returns **HTTP 426 Upgrade Required** with `{"code":"UPDATE_REQUIRED","minimumBuild":57}` when the build is unsupported. Exempt: health checks, the policy endpoint, logout, and crash reporting.
- `hts_net` maps 426 to an `UpdateRequired` event; `hts_update` listens and shows the force-update screen immediately, even mid-session.
- Headers can be spoofed by a determined attacker, so for high-risk APIs combine with **Play Integrity API** / **App Attest** (iOS) tokens, which prove the request comes from a genuine, unmodified build. [OPTIONAL, recommended for financial or sensitive apps.]
- Policy files/API are public and read-only; writes need PR approval (option A) or authenticated admin API (option B).

### 13.7 Raising the policy safely — the `hts-policy` tool

```text
$ hts-policy propose --package hts_auth --unsafe-below 1.2.1 --reason security --grace 48h

Reading hts_apps_registry (released state)…
app_a  android-play  first completed build with hts_auth ≥ 1.2.1: 57 (100 %, since 2026-11-24)
       → proposal: minimumSupportedBuild 54 → 57, graceUntil +48h
app_b  android-play  build 34 contains 1.2.1 but is IN ROLLOUT (20 %) → NOT READY, no change proposed
app_c  —             does not use hts_auth → no change
app_d  hts-server    no released build contains ≥ 1.2.1 → NOT READY (update PR #41 blocked by CI)

Opened PR hts-org/hts_update_policies#88 with 1 change (app_a). 2 apps not ready (see PR body).
```

Rules enforced by the tool (and by CI on the policies repo, which re-checks the registry):

1. Never propose `minimumSupportedBuild = N` unless build N's record is `completed` (100 % rollout) on that channel.
2. Never lower `latestBuild`.
3. Mandatory changes require 2 approvals (release manager + security/app owner).
4. Every policy change records `reason` and links the package release and app releases.

This is where "`hts_auth` was updated → all phones with the 3 apps are forced to update" becomes real, safely: the tool forces exactly the apps whose fixed builds are already fully available.

### 13.8 Private distribution alternative (HTS Distribution Server)

**First consider Managed Google Play [RECOMMENDED for internal/enterprise apps]:** with Android Enterprise (an EMM/MDM such as Microsoft Intune or Google's own management), HTS can publish *private apps* visible only to its organization's devices, with Play's update mechanisms, signing and infrastructure, and the EMM can force-install updates. No HTS-built server, no "unknown sources". The rest of this section applies only if devices cannot use Google Play at all (e.g. no Google services, or customer-owned devices without management).

**Hosting architecture:**

```text
App release CD ──(APK + metadata)──► Object storage (private bucket, versioned)
                                         │
                                         ▼
                                  CDN with signed URLs ◄── Distribution API (small service)
                                                              ▲   GET /apps/app_a/releases/latest
Installed app (hts_update) ───────────────────────────────────┘   → metadata + short-lived download URL
```

**Release metadata:**

```json
{
  "appId": "app_a",
  "applicationId": "com.hts.fieldsales",
  "versionName": "1.4.0",
  "versionCode": 57,
  "minSdk": 24,
  "apk": {
    "url": "https://dl.hts.example/app_a/57/app_a-57-universal.apk",
    "sizeBytes": 48211337,
    "sha256": "9f2c…"
  },
  "signingCertSha256": "AB:CD:…",
  "releasedAt": "2026-11-24T09:00:00Z",
  "notes": { "en": "Security fix in login." }
}
```

**Secure update flow on the device:**

1. `hts_update` gets the metadata over HTTPS (optionally signed, §13.3).
2. Downloads the APK to app-private storage; shows progress; resumes on failure.
3. Verifies **SHA-256** of the file equals `apk.sha256`.
4. Verifies the APK's **signing certificate** equals the *currently installed* app's certificate and `signingCertSha256` (Android `PackageManager.getPackageArchiveInfo(..., GET_SIGNING_CERTIFICATES)` via a small platform channel). Android itself refuses an update signed with a different key, but checking first gives a clear error instead of a failed install.
5. Verifies `applicationId` matches and `versionCode` is greater than the installed one.
6. Starts the system installer (`ACTION_VIEW`/`PackageInstaller` with a `FileProvider` URI). The user must confirm. **Silent installs are not possible** on unmanaged devices.
7. Requires `REQUEST_INSTALL_PACKAGES` in the manifest and the user granting "Install unknown apps" for this app the first time (the app deep-links to that setting).

**Android rules that cannot be bypassed:** same application ID; same signing key (or a key rotated with APK Signature Scheme v3 lineage); `versionCode` must increase; the user confirms each install. An app distributed through Google Play must **not** self-update from another source (Play policy). The private channel is for apps that are *not* on Play.

**Rollback:** Android does not allow installing a lower `versionCode` over a higher one. "Rollback" means releasing the old code again **with a new, higher build number** (e.g. build 58 = code of 56). The version code is inside the APK, so this is a rebuild from the old commit, not a re-upload of the old file. Keep all released APKs in versioned storage anyway, for audit and for users who need to reinstall a specific version.

**What changes vs. the Play design:** the artifact (APK instead of AAB), key custody (HTS keeps the real signing key; use a KMS/HSM or at minimum offline backup + restricted CI environment), the upload step, the update method in the policy (`hts_installer`), and the rollout logic (policy `rollout` field). **What stays the same:** packages, Cloudsmith, Renovate, app CI, App Manifest, registry, policy rules, backend enforcement.

### 13.9 Optional: code push for urgent Dart-only fixes

**Shorebird** (code push for Flutter) can deliver patches to the Dart code of already-installed release builds without a store release, within store policies for interpreted code. It does **not** change the architecture (packages still flow through Renovate and releases); it shortens the time to fix for Dart-only changes. It cannot ship native/plugin changes, new permissions or new assets that need native code. Treat it as an add-on for Phase 8+ if time-to-fix becomes a business problem. Pricing in §16.

---

## 14. Complete Architecture Diagrams

All diagrams use Mermaid and render in GitHub, GitLab and most Markdown viewers. An arrow means **the source component directly calls, pushes to, or triggers the target**. Components that never talk directly are not connected.

### Diagram 1 — Overall system architecture

```mermaid
flowchart LR
    subgraph DEV["Build-time: GitHub organization hts-org"]
        SM["hts_standard_model<br/>monorepo + Melos"]
        PCI["Platform CI<br/>(PR validation)"]
        PCD["Platform Release CD<br/>(Release PR → publish)"]
        FAN["Fan-out workflow"]
        REN["Renovate<br/>(GitHub Action)"]
        REG[("hts_apps_registry<br/>Central Apps Registry")]
        POLREPO["hts_update_policies<br/>(policy files, PR-reviewed)"]
        subgraph APPS["Application repositories"]
            A1["app_a"]
            A2["app_b"]
            A3["app_c"]
        end
        ACI["App CI (per repo)"]
        ACD["App Release CD (per repo)"]
    end

    CS[("Cloudsmith<br/>private Dart registry")]
    GP["Google Play Console<br/>tracks + staged rollout"]
    HDS["HTS Distribution Server<br/>(only if no Play)"]
    CDN["Update Policy Service<br/>(CDN JSON or backend API)"]
    BE["HTS backend APIs<br/>(426 enforcement)"]

    subgraph RUN["Run-time"]
        PH["Installed apps<br/>(embedded App Manifest)"]
        USR(("End users"))
    end

    SM -- "pull request" --> PCI
    SM -- "merge to main" --> PCD
    PCD -- "dart pub publish" --> CS
    PCD -- "repository_dispatch: package released" --> FAN
    FAN -- "read index/packages.json" --> REG
    FAN -- "run on affected repos only" --> REN
    REN -- "resolve new versions" --> CS
    REN -- "open/update PRs" --> APPS
    APPS -- "pull request" --> ACI
    ACI -- "pub get (lock file)" --> CS
    APPS -- "merge to main" --> ACD
    ACD -- "pub get (lock file)" --> CS
    ACD -- "upload AAB" --> GP
    ACD -. "upload APK (alternative)" .-> HDS
    ACD -- "write release record" --> REG
    POLREPO -- "validated by reading" --> REG
    POLREPO -- "CI publishes policy" --> CDN
    CDN -- "policy read at runtime by backend" --> BE
    PH -- "GET policy at start" --> CDN
    PH -- "API calls + X-App-Build" --> BE
    PH -- "in-app update / store" --> GP
    PH -. "download + install (alternative)" .-> HDS
    USR --- PH
```

| Connection | Meaning |
|---|---|
| Platform CD → Cloudsmith | The only writer of packages. |
| Platform CD → Fan-out → Registry → Renovate → Apps | A release becomes PRs only in apps that use the package. |
| App CI/CD → Cloudsmith | Download of the exact versions in `pubspec.lock`. |
| App CD → Play / HTS server | The only way new code reaches phones. |
| App CD → Registry | Released state (what users really have). |
| Policy repo → Registry | Policy CI *reads* the registry to refuse unsafe minimum builds. |
| Installed apps → Policy Service, Backend, Store | The only runtime connections. Apps never call Cloudsmith, GitHub or the registry. |

### Diagram 2 — Initial setup and bootstrap

```mermaid
flowchart TD
    S1["1. Create GitHub org settings, teams, rulesets"] --> S2["2. Create hts_standard_model<br/>(pub workspace + Melos 8)"]
    S2 --> S3["3. Move Standard Model code into packages<br/>hts_core, hts_ui, hts_net, hts_auth, …"]
    S3 --> S4["4. Create Cloudsmith workspace 'hts'<br/>+ private Dart repo 'hts-dart' + service accounts"]
    S4 --> S5["5. Store tokens as GitHub org secrets<br/>(publish token only in package-release environment)"]
    S5 --> S6["6. First Release PR → publish all packages at 1.0.0"]
    S6 --> S7{"7. Apps exist already?"}
    S7 -- "no" --> S8a["Create app_a, app_b from template<br/>(hosted hts_* deps, hts-app.yaml, workflows)"]
    S7 -- "yes" --> S8b["Migrate app: replace copied code<br/>with hts_* packages, add hts-app.yaml"]
    S8a --> S9["8. Commit pubspec.lock, first App CI green"]
    S8b --> S9
    S9 --> S10["9. First release through App CD<br/>(internal track → production)"]
    S10 --> S11["10. Create hts_apps_registry<br/>+ install Registry Bot GitHub App"]
    S11 --> S12["11. Run discovery scan → PR with apps/*.yaml + state/*.json"]
    S12 --> S13["12. Humans complete metadata, merge"]
    S13 --> S14["13. Backfill released state for current production builds<br/>(record-only mode; unknown = 'unknown')"]
    S14 --> S15["14. Create hts_update_policies with permissive policies<br/>(min build = oldest supported)"]
    S15 --> S16["15. Enable fan-out + Renovate, nightly reconciliation scan"]
```

Order matters: packages must be published (step 6) before any app can resolve them, and the registry is bootstrapped (steps 10–14) from apps that already have a lock file and at least one recorded release.

### Diagram 3 — Standard Model package modification and release

```mermaid
flowchart TD
    D["Developer: branch + change packages/hts_auth<br/>commit 'fix(hts_auth): …'"] --> PR["Open PR to main"]
    PR --> CI["Platform CI: format, layers, analyze,<br/>test changed + dependents, publish dry-run,<br/>API diff, commit lint, showcase build"]
    CI -- "fails" --> FIX["Developer fixes, pushes again"] --> CI
    CI -- "passes" --> REV{"Code review<br/>(CODEOWNERS of hts_auth)"}
    REV -- "changes requested" --> FIX
    REV -- "approved" --> M["Squash-merge to main<br/>(no version change yet)"]
    M --> RP["Release manager runs release-prepare.yml"]
    RP --> RPR["Release PR: versions + CHANGELOGs<br/>(melos version, no tag, no commit to main)"]
    RPR --> RREV{"2 approvals:<br/>bumps and notes correct?"}
    RREV -- "wrong bump" --> RP
    RREV -- "approved" --> RM["Merge Release PR"]
    RM --> PUB["release-publish.yml"]
    PUB --> APP{"Runs on main with the<br/>package-release environment?"}
    APP -- "no (PR or other branch)" --> STOP["Secret unavailable:<br/>nothing published"]
    APP -- "yes" --> P1["Per package, in layer order:<br/>skip if tag exists"]
    P1 --> P2["dry-run → publish to Cloudsmith<br/>(retry ×3)"]
    P2 -- "fails" --> ALERT["Job fails, alert;<br/>re-run is idempotent"]
    P2 --> P3["Verify version visible in Cloudsmith"]
    P3 --> P4["Create tag hts_auth-v1.2.1 + GitHub Release"]
    P4 --> EV["One repository_dispatch:<br/>hts-package-released [hts_auth 1.2.1, …]"]
    EV --> NEXT["Fan-out (Diagram 4)"]
```

### Diagram 4 — Dependency update automation

```mermaid
flowchart TD
    E["Event: hts_auth 1.2.1 released"] --> Q["Fan-out reads registry index:<br/>apps whose default-branch lock file contains hts_auth"]
    Q --> F["Filter: lifecycle active/maintenance<br/>and update_automation.enabled"]
    F --> L["app_a (^1.2.0, uses 1.2.0)"]
    F --> LB["app_b (^1.1.0, uses 1.1.4)"]
    F --> LD["app_d (^0.9.0 — old major)"]
    F -. "skipped: archived" .-> LX["app_x"]
    F -. "not affected: no hts_auth" .-> LC["app_c"]

    L --> R["Run Renovate on app_a, app_b, app_d<br/>limited to released packages"]
    LB --> R
    LD --> R

    R --> RA["app_a: in-range → lock file only<br/>PR 'HTS platform packages'"]
    R --> RB["app_b: in-range → lock file only<br/>(existing PR updated, not duplicated)"]
    R --> RD{"app_d: constraint excludes 1.2.1"}
    RD --> RD1["Separate major PR: constraint ^1.2.1<br/>label breaking-change, migration notes"]
    RD1 --> RD2{"Resolves?"}
    RD2 -- "no" --> RD3["PR/issue with resolver error<br/>→ fan-out summary: BLOCKED"]
    RD2 -- "yes" --> RD4["PR open, needs owner review"]

    RA --> CI["Each app's own CI (Diagram 5)"]
    RB --> CI
    RD4 --> CI
    R --> SUM["Fan-out summary to Slack/issue:<br/>opened, updated, blocked, skipped"]
```

### Diagram 5 — Application CI/CD

```mermaid
flowchart TD
    PR["Update PR in app_a"] --> C1["App CI: pub get --enforce-lockfile"]
    C1 --> C2["Lock-diff guard: only hts_* changed"]
    C2 --> C3["format · analyze · tests · OSV scan<br/>release build (unsigned) · smoke tests"]
    C3 -- "fails" --> BL["PR stays red; owner + platform notified;<br/>app keeps old version"]
    C3 -- "passes" --> AM{"Auto-merge rules met?<br/>(§9.6)"}
    AM -- "no" --> RV["CODEOWNERS review"] --> MG["Merge to main"]
    AM -- "yes" --> MG
    MG --> B1["app-release.yml (concurrency: 1 per app)"]
    B1 --> B2["Next build number from registry"]
    B2 --> B3["Generate App Manifest from pubspec.lock"]
    B3 --> B4["Signing material from 'app-build' environment"]
    B4 --> B5["flutter build appbundle<br/>--build-number N --obfuscate"]
    B5 --> B6["verify_manifest (lock ↔ manifest ↔ N)"]
    B6 --> B7["Upload to Play internal track"]
    B7 --> B8["Registry: release record N, status internal"]
    B8 --> QA["QA on internal track"]
    QA --> PRM{"Promotion PR approved<br/>(release managers)"}
    PRM --> R1["Production staged rollout 10–20 %<br/>registry: in_rollout"]
    R1 --> MON{"Crash-free and error rates OK?"}
    MON -- "no" --> HALT["Halt rollout; registry: halted;<br/>fix forward with build N+1"]
    MON -- "yes" --> R2["Increase to 100 %<br/>registry: completed"]
    R2 --> POL["Now eligible for policy change (§13.7)"]
```

### Diagram 6 — Runtime force update

```mermaid
flowchart TD
    O["User opens app"] --> M["Read embedded App Manifest<br/>(build 55)"]
    M --> X["Cross-check with OS build number"]
    X --> F["GET policy (timeout 3 s)"]
    F -- "200 OK" --> SV["Cache policy + time"] --> D
    F -- "error/timeout" --> CC{"Cached policy younger<br/>than maxCacheAge?"}
    CC -- "yes" --> D
    CC -- "no" --> OK
    D{"decide(build, policy, now)"}
    D -- "build ≥ recommended" --> OK["Continue to app"]
    D -- "build < recommended" --> SOFT["Continue + update banner"]
    D -- "unsupported, before graceUntil" --> GR["Dialog with deadline<br/>Update / Later"]
    D -- "unsupported, after grace or blocked build" --> FU["Full-screen Force Update"]
    GR -- "Later" --> OK
    GR -- "Update" --> UP
    FU --> UP{"Update method"}
    UP -- "Play" --> IAU["Play in-app immediate update"]
    UP -- "Store link" --> ST["Open store page"]
    UP -- "HTS server" --> HI["Download → verify SHA-256 + signer<br/>→ system installer (user confirms)"]
    IAU -- "no update available on Play" --> REP["Show store link + support,<br/>report 'policy ahead of rollout'"]
    IAU --> NEW["New build installed (manifest build 57)"]
    ST --> NEW
    HI --> NEW
    NEW --> O
    OK --> API["Later API calls carry X-App-Build"]
    API -- "426 Upgrade Required" --> FU
```

### Diagram 7 — Complete end-to-end workflow (main diagram)

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Platform developer
    participant SM as hts_standard_model (GitHub)
    participant PCI as Platform CI
    participant PCD as Platform Release CD
    participant CS as Cloudsmith
    participant FAN as Fan-out workflow
    participant REG as Apps Registry
    participant REN as Renovate
    participant APP as app_a repo + App CI
    participant ACD as App Release CD
    participant GP as Google Play
    actor RM as Release manager
    participant POL as Policy repo + Update Policy Service
    participant PH as Phones with app_a build 55
    actor User as End user

    Dev->>SM: PR "fix(hts_auth): …"
    SM->>PCI: run validation
    PCI-->>SM: green (changed + dependents tested, API diff OK)
    Dev->>SM: squash-merge after review
    RM->>PCD: run release-prepare
    PCD->>SM: Release PR (hts_auth 1.2.0 → 1.2.1)
    RM->>SM: approve + merge Release PR
    SM->>PCD: release-publish (runs only from main)
    PCD->>CS: dart pub publish hts_auth 1.2.1
    PCD->>CS: verify version visible
    PCD->>SM: tag hts_auth-v1.2.1 + GitHub Release
    PCD->>FAN: dispatch "released: hts_auth 1.2.1"
    FAN->>REG: who uses hts_auth? (development state)
    REG-->>FAN: app_a, app_b (app_c not affected)
    FAN->>REN: run for app_a, app_b only
    REN->>CS: resolve hts_auth 1.2.1
    REN->>APP: PR updating pubspec.lock
    APP->>CS: pub get --enforce-lockfile
    APP-->>APP: CI green, reviewed, merged
    APP->>ACD: push to main
    ACD->>ACD: manifest from lock file, build 57, sign
    ACD->>GP: upload AAB to internal track
    ACD->>REG: release record 57 (internal)
    RM->>GP: promote 57 to production 20 % → 100 %
    RM->>REG: record status completed
    Note over PH,GP: Users can now get build 57 from Play.<br/>Only from this point may the policy be raised.
    RM->>POL: hts-policy propose → PR min build 57 (checked against registry)
    POL-->>POL: approved, published to CDN
    User->>PH: open app_a (build 55)
    PH->>POL: GET policy
    POL-->>PH: minimumSupportedBuild 57
    PH-->>User: Force Update screen
    User->>GP: in-app update
    GP-->>PH: build 57 installed (manifest: hts_auth 1.2.1)
    PH->>POL: GET policy → OK
    PH-->>User: app opens normally
```

**Responsibilities in the main workflow:** the platform team owns steps 1–12 (change, review, release, publish); automation owns 13–17 (find affected apps, open PRs); the app team owns 18–23 (CI, merge, build, upload, record); the release manager owns rollout and the policy change (24–27); devices and users complete 28–35. The note after step 25 is the central safety rule of the whole architecture.

---

## 15. Tools & Technologies

### 15.1 Evaluation of the candidate list

| Area | Candidate | Verdict | Why |
|---|---|---|---|
| Source control | GitHub | **Mandatory** | Already the brief's choice; Actions, rulesets, GitHub Apps, environments are used throughout. |
| Monorepo management | Melos 8 | **Mandatory** (free) | Workspace scripts, change filtering, Conventional-Commit versioning. |
| Private Dart registry | Cloudsmith | **Mandatory (or an equivalent)** | Apps in separate repos need a real package host with versions. Alternatives in §15.3. |
| CI/CD | GitHub Actions | **Mandatory** | Same platform as the code; reusable workflows; environments for approvals. |
| Dependency PRs | Renovate | **Mandatory** (free) | Replaces a custom PR bot (§9.1). |
| Central Apps Registry | Git repo (YAML/JSON) | **Mandatory**, free | PostgreSQL only later (§8.6). |
| Backend API | — | **Not needed as a new service** | Policy is static files on a CDN; 426 enforcement is middleware in HTS's existing backends. |
| Update policy hosting | Cloudflare R2 + CDN (or Firebase Remote Config) | **Mandatory** (one of them) | Cheapest highly available option. |
| App distribution | Google Play Console | **Mandatory** for Play apps | Organization account, one-time fee. |
| Private APK distribution | HTS Distribution Server | **Optional** | Only if devices cannot use Play; prefer Managed Google Play for internal apps. |
| Secrets | GitHub Actions secrets + environments | **Mandatory**, included | A separate vault (HashiCorp Vault, cloud KMS) is optional; signing keys benefit from KMS/HSM in the private channel. |
| Notifications | GitHub notifications + Slack/Teams webhook | Slack **optional** | Use whatever chat HTS already uses; webhooks are free. |
| Crash/error monitoring | Firebase Crashlytics | **Mandatory** (free) | Rollout health gates (§11.4). Sentry optional. |
| Security scanning | OSV-Scanner, Dependabot alerts, gitleaks | **Mandatory** (free) | GitHub Advanced Security / Snyk optional (§17). |
| Code push | Shorebird | **Optional** | Faster Dart-only hotfixes (§13.9). |

### 15.2 Tool cards

Prices: see §16 (official sources, checked 2026-11-08).

| # | Tool | Purpose | Used by | Account / plan [RECOMMENDED] | Mandatory | Main alternatives |
|---|---|---|---|---|---|---|
| 1 | **GitHub** | Repos, PRs, rulesets, Apps, Actions | Everything build-time | Organization on **Team** plan | Yes | GitLab (CI included, needs re-doing all workflows); Bitbucket |
| 2 | **GitHub Actions** | Platform CI/CD, app CI/CD, fan-out, Renovate runs | All pipelines | Included minutes of the plan + pay-as-you-go | Yes | Codemagic (Flutter-specialized, macOS builds), Bitrise, self-hosted runners |
| 3 | **Melos 8** | Workspace tooling | Standard Model | Free (Apache-2.0) | Yes | Plain pub workspaces + shell scripts (lose versioning automation) |
| 4 | **Cloudsmith** | Private Dart package registry | Platform CD (write), CI/devs (read), Renovate | Free Core to start if its limits suffice; paid plan on quote | Yes (or alternative) | OnePub (Dart-specific SaaS), self-hosted `unpub` (open source, needs MongoDB + ops), JFrog Artifactory (verify pub support), Git-tag dependencies (§15.3) |
| 5 | **Renovate** | Update PRs | Fan-out, nightly runs | Free (self-hosted GitHub Action, or Mend Renovate app) | Yes | Dependabot (`pub` + private `pub-repository`, schedule only), custom bot |
| 6 | **Google Play Console** | Distribution, tracks, staged rollout, Play App Signing | App CD, users | Organization developer account | Yes (Play apps) | Managed Google Play (internal apps, needs EMM), HTS server |
| 7 | **Apple Developer Program** | iOS distribution | App CD (iOS) | Organization membership | Only for iOS | — |
| 8 | **Cloudflare R2 (+ CDN)** | Policy JSON hosting; APK storage for private channel | Policy publish CI, apps | Pay-as-you-go with free tier | Yes (policy) | Firebase Remote Config, AWS S3 + CloudFront, HTS backend endpoint |
| 9 | **Firebase Crashlytics** | Crash-free rate for rollout gates; manifest mismatch reports | Apps | Free | Yes | Sentry |
| 10 | **OSV-Scanner / gitleaks / Dependabot alerts** | Vulnerability + secret scanning | CI | Free | Yes | GitHub Advanced Security, Snyk |
| 11 | **Sentry** | Richer error monitoring, release health per build | Apps | Developer (free) or Team | Optional | Crashlytics only |
| 12 | **Slack** | Notifications, fan-out summaries | Workflows | Use existing workspace | Optional | Microsoft Teams, email |
| 13 | **PostgreSQL (Supabase / Neon)** | Registry DB at scale | Registry (Phase "C") | Supabase Pro or Neon Launch | Optional (later) | Any managed Postgres |
| 14 | **Shorebird** | Code push | App CD | Pro or Business | Optional | None equivalent for Flutter |
| 15 | **fastlane / r0adkll/upload-google-play** | Play uploads and promotion | App CD | Free (open source) | Yes (one of them) | Gradle Play Publisher |

### 15.3 If Cloudsmith is not approved

| Alternative | Works? | Trade-offs |
|---|---|---|
| **Git dependencies pinned to tags** (`git: {url, path: packages/hts_auth, ref: hts_auth-v1.2.1}`) | Yes, zero cost | No version *ranges*: every update is an explicit ref change; `pub` cannot pick "latest compatible", so the resolver cannot reconcile `hts_core` versions across packages: conflicts appear as errors that need manual alignment. Renovate's support for pub git refs is limited. Acceptable for a 2-app pilot, **not** for 10+ apps. |
| Self-hosted pub server (`unpub` or similar) | Yes | HTS operates a database-backed service, its auth, backups and upgrades; open-source projects in this space are lightly maintained. |
| OnePub | Yes (Dart-specific SaaS with a free tier) | Smaller vendor; check pricing and limits on onepub.dev. |

---

## 16. Subscription Pricing & Cost Estimation

### 16.1 Basis

- **Checked on:** 2026-11-08. **Currency:** USD. **Excludes** taxes. For an Egyptian company, the amount charged can differ because of VAT on foreign digital services, card or bank FX fees, and exchange rates.
- **Sources:** official vendor pages only (links in each row and in §23). Where the official page could not be confirmed, the row says so and **no number is used in the totals**.
- **Billing:** "monthly" = month-to-month list price. "Annual" = 12 × monthly unless the vendor publishes an annual discount (then shown).

### 16.2 Prices by tool

| Tool | Free plan | Paid plan(s) relevant to HTS | Quotas / overage | Pricing basis | Source |
|---|---|---|---|---|---|
| **GitHub** | Free: $0; 2,000 Actions min/mo for private repos; 500 MB artifacts/packages storage | **Team $4/user/mo**: 3,000 Actions min/mo, 2 GB storage. Enterprise Cloud $21/user/mo: 50,000 min, 50 GB | Included usage is now a dollar credit computed at the Linux 2-core rate. Storage over quota $0.25/GB-mo; Actions cache $0.07/GB-mo beyond 10 GB/repo | Per seat + usage. No annual price published | [github.com/pricing](https://github.com/pricing), [Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions) |
| **GitHub Actions runners** | (from plan credit) | Linux 2-core **$0.006/min**; Linux 1-core $0.002; Windows 2-core $0.010; **macOS $0.062/min** | Hosted runner prices cut up to 39 % on 2026-01-01; the announced self-hosted runner fee was postponed (self-hosted currently free) | Per minute | [Runner pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing), [2026 changes](https://github.com/resources/insights/2026-pricing-changes-for-github-actions) |
| **GitHub Advanced Security** | — | Secret Protection **$19**, Code Security **$30** per active committer/mo | — | Per active committer | [Advanced Security](https://github.com/security/advanced-security) |
| **Dependabot** | Free | — | — | — | GitHub docs |
| **Cloudsmith** | **Core: $0.** The official page's limits could not be confirmed: one capture shows 500 MB storage / 1 GB delivery, another 5 GB / 25 GB. A free open-source plan exists (not applicable to private packages) | **Not confirmed — the official pricing page refused automated access (HTTP 429).** Third-party listings disagree ($89–$699/mo) and are **not used here**. Treat as **Contact Sales / confirm on cloudsmith.com/pricing** | Usage-based: storage and *outgoing* delivery bytes only (uploads and request counts are free); paid plans pay per GB beyond allowance | Usage + plan | [cloudsmith.com/pricing](https://cloudsmith.com/pricing), [Billing docs](https://docs.cloudsmith.com/support/billing) |
| **Google Play Console** | — | **$25 one-time** registration | — | One-time | [Play Console help](https://support.google.com/googleplay/android-developer/answer/6112435) |
| **Apple Developer Program** | — | **$99/year** (Enterprise program $299/yr, not needed for App Store apps) | — | Annual | [developer.apple.com](https://developer.apple.com/support/enrollment/) |
| **Firebase Remote Config** (option C) | Spark: up to 100k fetches/day/project | Blaze: first 100k/day free; 100k–10M/day $0.06 per 10k; >10M/day $0.01 per 10k (effective 2026-09-01) | — | Usage | [firebase.google.com/pricing](https://firebase.google.com/pricing) |
| **Firebase Crashlytics** | Free on Spark and Blaze | — | — | — | same |
| **Cloudflare R2** | 10 GB-mo storage, 1M Class A and 10M Class B operations/mo | $0.015/GB-mo storage; Class A $4.50/M; Class B $0.36/M; **egress free** | — | Usage | [R2 pricing](https://developers.cloudflare.com/r2/pricing/) |
| **AWS S3** (reference) | $200 credits for 6 months for new accounts; first 100 GB/mo internet egress free | Standard storage $0.023/GB-mo (us-east-1, first 50 TB) | Egress beyond 100 GB: rate not confirmed here | Usage | [aws.amazon.com/s3/pricing](https://aws.amazon.com/s3/pricing/) |
| **Supabase** (registry DB, later) | Free: 500 MB DB, pauses after 1 week idle | **Pro from $25/mo** (8 GB disk, 250 GB egress, $10 compute credit) | $0.125/GB disk, $0.09/GB egress over quota | Plan + usage | [supabase.com/pricing](https://supabase.com/pricing) |
| **Neon** (alternative) | Free: 100 CU-hours/project, 1 GB storage/project | Launch: no minimum; $0.106/CU-hour, $0.35/GB-mo | 500 GB egress then $0.10/GB | Usage | [neon.com/pricing](https://neon.com/pricing) |
| **Sentry** (optional) | Developer: free, 5k errors, 1 user | **Team $29/mo** ($26/mo billed annually), 50k errors; Business $89/mo ($80 annually) | Overage rate not shown on the page | Plan + volume | [sentry.io/pricing](https://sentry.io/pricing/) |
| **Slack** (optional) | Free: 90 days history, 10 apps | **Pro $8.75/user/mo** monthly or $7.25 annually | — | Per seat | [slack.com/pricing](https://slack.com/pricing) |
| **Snyk** (optional) | Free: 200 open-source tests/mo, 100 code tests/mo | Team "starts at $25/month" (page does not clearly say whether per developer); Enterprise: **Contact Sales — no public fixed price** | — | Seats/credits | [snyk.io/plans](https://snyk.io/plans/) |
| **Shorebird** (optional) | Hobby: $0, 5,000 patch installs/mo | **Pro $20/mo** ($240/yr), 50k installs; Business $400/mo ($4,800/yr), 1M installs; Enterprise custom | $1 per 2,500 extra patch installs | Usage | [shorebird.dev/pricing](https://shorebird.dev/pricing) |
| Melos, Renovate (self-hosted / Mend app), fastlane, OSV-Scanner, gitleaks, dart_apitool | Free / open source | — | — | — | Project pages |

Items **not priced** here (no defensible public number gathered): Cloudsmith paid tiers; Managed Google Play's EMM/MDM licensing (per-device, depends on the vendor HTS already uses); Codemagic/Bitrise (not recommended in the base design).

### 16.3 Scenario A — Initial setup

**Assumptions:** 2 Android apps (Play), 6 packages, 5 GitHub seats, ~60 platform PRs + ~80 app PRs a month, ~10 app releases a month, nightly emulator tests, no iOS yet.

| Item | Calculation | Monthly |
|---|---|---|
| GitHub Team | 5 × $4 | $20.00 |
| Actions minutes | Platform PRs 60 × 10 min = 600; app PRs 80 × 12 = 960; releases 10 × 15 = 150; nightly emulator 30 × 20 = 600; Renovate ≈ 100 → **≈ 2,410 Linux min** < 3,000 included | $0.00 |
| Cloudsmith | Packages are small (~0.2–1 MB each); 6 packages × ~10 versions ≈ < 60 MB stored. Delivery with CI caching ≈ 1–3 GB/mo. **May fit the free Core tier depending on its actual limits; otherwise a paid tier on quote** | $0 – quote |
| Policy hosting (R2) | A few JSON files; reads mostly served from cache; within free tier | $0.00 |
| Crashlytics, Renovate, Melos, scanners | Free | $0.00 |
| **Mandatory monthly** | | **$20 + Cloudsmith** |
| **Mandatory annual** | 12 × $20 | **$240 + Cloudsmith** |
| One-time | Google Play registration | **$25** |
| Optional | Apple Developer if iOS ($99/yr); macOS runners if iOS (≈ 20 builds × 25 min × $0.062 ≈ **$31/mo**) | — |

### 16.4 Scenario B — Growing company

**Assumptions:** 10 apps, 12–15 packages, 15 seats, ~150 platform PRs + ~600 app PRs a month (including Renovate PRs), ~80 releases a month, ~50k daily active users per app.

| Item | Calculation | Monthly |
|---|---|---|
| GitHub Team | 15 × $4 | $60.00 |
| Actions minutes | Platform 150 × 12 = 1,800; app PRs 600 × 12 = 7,200; releases 80 × 15 = 1,200; nightly emulator 30 × 30 = 900; Renovate ≈ 150 → **≈ 11,250 min**; overage (11,250 − 3,000) × $0.006 | $49.50 |
| Cloudsmith | Storage < 1 GB; delivery ≈ 10–20 GB/mo (CI caching reduces it). Likely beyond free Core → **paid tier on quote** | quote |
| Policy hosting (R2) | 10 apps × 50k DAU × 3 opens/day ≈ 45M reads/mo. Cached at the CDN, most never reach R2. Worst case all misses: (45M − 10M free) × $0.36/M ≈ $12.60 | $0 – $12.60 |
| **Mandatory monthly** | | **≈ $110 – $123 + Cloudsmith** |
| **Mandatory annual** | 12 × ($109.50 to $122.10) | **≈ $1,314 – $1,465 + Cloudsmith** |
| Optional | Sentry Team $29 (or $26 annual); Slack Pro 15 × $8.75 = $131.25 (only if not already paid); iOS: Apple $99/yr + macOS runners ≈ 10 apps × 4 builds × 25 min × $0.062 ≈ $62/mo; Shorebird Pro $20 | ≈ $242/mo if all |

### 16.5 Scenario C — Larger organization

**Assumptions:** 25 apps, 25 packages, 40 seats, ~30,000 Linux CI min/mo, registry moved to PostgreSQL, stronger security tooling.

| Item | Calculation | Monthly |
|---|---|---|
| GitHub Team | 40 × $4 | $160.00 |
| Actions overage | (30,000 − 3,000) × $0.006 | $162.00 |
| *Alternative:* GitHub Enterprise Cloud | 40 × $21 = $840, includes 50,000 min → $0 overage. Worth it **only** for SAML SSO, audit-log streaming, enterprise policies | ($840.00) |
| Registry DB | Supabase Pro | $25.00 |
| Policy + private APK hosting (R2) | Worst-case uncached policy reads ≈ 100M/mo → (100M − 10M) × $0.36/M ≈ $32.40; APK storage ~30 GB × $0.015 ≈ $0.45 (egress free) | ≈ $33 |
| Cloudsmith | Paid tier, **quote** | quote |
| **Mandatory monthly (Team path)** | 160 + 162 + 25 + 33 | **≈ $380 + Cloudsmith** |
| **Mandatory annual** | 12 × $380 | **≈ $4,560 + Cloudsmith** |
| Optional | GitHub Advanced Security for, e.g., 30 active committers: 30 × ($19 + $30) = **$1,470/mo**; Sentry Business $89; Shorebird Business $400; Snyk Team (confirm basis) | varies |

**What could raise costs:** macOS minutes for iOS (10× Linux price); un-cached CI (each `pub get` downloading everything, which raises both Actions minutes and Cloudsmith delivery); long emulator suites on every PR; GitHub Advanced Security per committer; Shorebird patch installs beyond quota.

### 16.6 Consolidated budget table (Scenario B, recommended plans)

| Tool | Recommended plan | Monthly | Annual | Mandatory/Optional |
|---|---|---:|---:|---|
| GitHub | Team, 15 seats | $60.00 | $720.00 | Mandatory |
| GitHub Actions | Pay-as-you-go beyond 3,000 min | ≈ $49.50 | ≈ $594.00 | Mandatory |
| Cloudsmith | Plan per quote | quote | quote | Mandatory (or alternative §15.3) |
| Cloudflare R2 + CDN | Pay-as-you-go | $0 – $12.60 | $0 – $151.20 | Mandatory (policy hosting) |
| Google Play Console | Organization account | — | $25 one-time | Mandatory |
| Firebase Crashlytics | Free | $0 | $0 | Mandatory |
| Renovate, Melos, fastlane, OSV-Scanner, gitleaks | Open source | $0 | $0 | Mandatory |
| Apple Developer Program | Organization | — | $99 | Only if iOS |
| macOS runners | Pay-as-you-go | ≈ $62 | ≈ $744 | Only if iOS |
| Sentry | Team (annual billing) | $26 | $312 | Optional |
| Slack | Pro (annual billing), 15 seats | $108.75 | $1,305 | Optional (if not already used) |
| Shorebird | Pro | $20 | $240 | Optional |
| **Total mandatory (excl. Cloudsmith)** | | **≈ $110 – $123** | **≈ $1,314 – $1,465 + $25 once** | |

### 16.7 Minimum viable setup (low cost, no dead ends)

| Choose now | Cost | Why it does not block growth |
|---|---|---|
| GitHub **Team** (not Free) | $4/seat | Required for protected branches/rulesets, CODEOWNERS-required reviews and environment secrets on private repos. (Environment *required reviewers* need Enterprise; this design uses PR approvals instead.) |
| Cloudsmith **free Core** if its limits cover the pilot, otherwise the smallest paid tier | $0 → quote | Same URLs later; upgrading the plan changes nothing in `pubspec.yaml`. |
| Registry as a **Git repo** | $0 | JSON records map 1:1 to the PostgreSQL schema (§8.4). |
| Policy as **static files on R2** | ≈ $0 | Same JSON schema works behind a future backend endpoint. |
| Crashlytics only | $0 | Sentry can be added without code changes elsewhere. |
| Renovate self-hosted Action | $0 | Same config works with the Mend app later. |
| Skip: GitHub Advanced Security, Snyk, Shorebird, Enterprise, PostgreSQL, HTS distribution server | $0 | All are additive; none changes the design. |

**MVP recurring cost: about $20–$60 per month plus the Cloudsmith plan, and $25 once.**

---

## 17. Security & Governance

### 17.1 Identities and tokens

| Identity | Type | Permissions (least privilege) | Stored as | Rotation |
|---|---|---|---|---|
| **HTS Automation** | GitHub App | `contents:write`, `pull-requests:write` on app repos (Renovate, Release PR); `actions:write` for dispatch | App private key in org secret | Rotate private key yearly or on staff change; short-lived installation tokens (1 h) are minted per job |
| **HTS Registry Bot** | GitHub App | `contents:read` on app repos; `contents:write` on `hts_apps_registry` only | Org secret limited to repos that run release CD | Same |
| `svc-platform-release` | Cloudsmith service account | Write to `hts-dart` | `CLOUDSMITH_PUBLISH_TOKEN` in `package-release` environment of `hts_standard_model` | 90 days |
| `svc-ci-read` | Cloudsmith service account | Read `hts-dart` | `CLOUDSMITH_READ_TOKEN` org secret, selected repos | 180 days |
| Developers | Personal Cloudsmith accounts | Read only | `dart pub token` on their machine | Revoked on offboarding (SSO/SCIM if plan allows) |
| Play publisher | Google Cloud service account | Play Console: release to tracks for the specific apps only | `PLAY_SERVICE_ACCOUNT_JSON` in `production` / `app-build` environments | Yearly; prefer Workload Identity Federation (OIDC) over JSON keys where possible |
| Android upload key | Keystore | Signs uploads only (Play App Signing holds the real key) | Base64 secret in `app-build` environment + offline encrypted backup | Resettable via Play support if lost |
| Private-channel signing key | Keystore / KMS | Signs APKs users install | KMS/HSM preferred; else environment secret + offline backup in two locations | **Never** rotate casually: rotation needs APK Signature Scheme v3 lineage |

**GitHub App vs personal access token (PAT):** use GitHub Apps everywhere. PATs are tied to a person (leave the company → automation breaks), have broad scopes, and long lifetimes. Apps have per-repository installation, fine-grained permissions, 1-hour tokens, and their actions are attributed to the bot in audit logs. **[REQUIRED before production]**

### 17.2 Repository and release governance

- Rulesets on `main` of every repo (§10.7): PR required, CODEOWNERS review, required checks, no force push, squash only.
- Tag protection for `hts_*-v*` and `v*` tags: only the release workflow identity creates them.
- Two approvals for Release PRs, policy PRs that make updates mandatory, and production promotion PRs.
- Workflow files themselves are code-owned by the platform/DevOps team (`/.github/ @hts-org/devops`), because changing a workflow can exfiltrate secrets.
- Third-party Actions are pinned by **commit SHA**, not tag, and updated by Renovate (`github-actions` manager).
- `pull_request_target` is **not** used; fork PRs get no secrets.

### 17.3 Supply-chain security

| Control | Phase | Notes |
|---|---|---|
| Cloudsmith immutability (no overwrite) | Before production | Prevents a version silently changing under apps' lock files. |
| `pub get --enforce-lockfile` in CI and release | Before production | Builds use exactly the reviewed versions. Pub also verifies content hashes recorded in `pubspec.lock`. |
| OSV-Scanner on `pubspec.lock` (PR + nightly) | Before production | Free; uses the Open Source Vulnerabilities database, which covers pub.dev packages. |
| Dependabot alerts | Before production | Free; supplementary alerts for the `pub` ecosystem. |
| Secret scanning (gitleaks in CI) | Before production | GitHub Secret Protection is the paid alternative. |
| Build provenance attestations for release artifacts (`actions/attest-build-provenance`) | Later | Proves an AAB/APK was built by the HTS workflow from a given commit. |
| Cloudsmith upstream proxy with allow-list for pub.dev | Later [OPTIONAL] | Central control of which third-party packages may be used. |
| SBOM (Software Bill of Materials) per release | Later | The App Manifest already covers `hts_*`; an SBOM generator can cover all packages for compliance. |

### 17.4 Runtime security

- Policy endpoint: HTTPS only, read-only, optional Ed25519 signature (§13.3); no user data in requests beyond app ID, platform, build, flavor.
- Backend enforcement with HTTP 426 (§13.6); Play Integrity / App Attest for sensitive APIs.
- Private channel: SHA-256 + signer check before install (§13.8); signed, short-lived download URLs.

### 17.5 Audit logs

| Event | Where it is recorded |
|---|---|
| Who changed a package, who approved, what was released | Git history, PR reviews, tags, GitHub Releases |
| Who published to Cloudsmith | Cloudsmith audit log (service account identity) |
| Which builds were released, when, at what rollout | Registry `status_history` (commits by the Registry Bot) + Play Console history |
| Who changed an update policy and why | `hts_update_policies` PRs (reason field mandatory) |
| Org-level changes (permissions, secrets) | GitHub organization audit log (stream it to storage with Enterprise; export periodically on Team) |

### 17.6 Mandatory before production vs. later

| Before the first production release through this pipeline | Can follow later |
|---|---|
| GitHub Apps instead of PATs; rulesets; CODEOWNERS; SHA-pinned actions | Build provenance attestations |
| Cloudsmith service accounts, immutability, publish token only on `main` | Upstream proxy / allow-list |
| Play App Signing; upload key backup; Play service account scoped per app | Workload Identity Federation for Play uploads |
| `--enforce-lockfile`, OSV-Scanner, gitleaks | GitHub Advanced Security / Snyk |
| Backend 426 enforcement for apps with sensitive data | Play Integrity / App Attest |
| Policy changes via reviewed PRs | Signed policy documents |

---

## 18. Failure Handling & Recovery

### 18.1 Failure matrix

| Failure | Detection | Immediate effect | Recovery | Prevention |
|---|---|---|---|---|
| Platform CI red | PR checks | PR cannot merge | Fix and push | — |
| Publish failed | Workflow failure + alert | Package not released | Re-run (idempotent, §10.5) | Dry-run in PR CI |
| Bad package released | App CI failures, crash reports | Only apps that merged and released it are affected | New patch version (revert); mark old version retracted; policy tooling may block builds containing it once fixed builds exist | API diff, integration tests, Release PR review |
| Fan-out failed | Workflow failure | Apps not notified | Manual `workflow_dispatch`; nightly Renovate catches up | Concurrency group, retries |
| Renovate cannot resolve | PR/issue with error; fan-out summary | App stays on old version | Coordinated package releases; manual fix | Layer rules, caret constraints, compatible releases |
| App CI red on update PR | PR checks | App not updated | App team fixes or platform fixes forward | Contract tests in packages |
| App release build failed | Workflow failure | No new build | Re-run; build number not consumed until the registry record is written | Release-mode build in PR CI |
| Upload to Play rejected (policy, versionCode) | Workflow failure | No release | Fix metadata or bump build | Registry-based build counter |
| Bad app build in rollout | Crash-free rate drops | Fraction of users affected | **Halt rollout** (promotion PR `halt: true`), fix forward with build N+1 | Staged rollout, Crashlytics gates |
| Policy raised too early | "Play says no update available" reports from devices | Some users blocked | **Revert the policy PR** (minutes, CDN purge) | `hts-policy` + policy CI check `completed` status |
| Policy CDN outage | Synthetic monitor | Apps fail open, use cache | Restore; nothing else needed | Fail-open design (§13.5) |
| Registry corrupted / wrong record | Schema validation, drift scan | Wrong fan-out or policy proposals | `git revert` of the bad commit | Bot-only writes for `releases/`, schema check |
| Lost upload key | — | Cannot upload to Play | Play support upload-key reset (days) | Offline encrypted backup |
| Lost private-channel signing key | — | Existing installs cannot be updated | Users must uninstall/reinstall a new app identity | KMS/HSM, two offline backups |

### 18.2 Retries and duplicate-run prevention

- Every workflow that writes something has a `concurrency:` group (publish: global; fan-out: global; app release: per repo; promotion: per repo).
- Writes are idempotent: version already published → skip; tag exists → skip; registry record for build N exists → update instead of creating.
- External calls (publish, upload, registry commit) retry 3× with back-off; then fail loudly (Slack/issue).

### 18.3 Package rollback and deprecation

1. Publish `x.y.(z+1)` reverting the defect; normal fan-out.
2. Mark the bad version retracted (where supported) and note it in CHANGELOG.
3. Run `hts-policy propose --package hts_x --unsafe-below x.y.(z+1)` once fixed app builds are completed.
4. Deprecate whole packages with `discontinued` / a README notice and a final minor release adding `@Deprecated` to the entry point.

### 18.4 Application release rollback

Play cannot roll back to a lower `versionCode`. Options: **halt** the staged rollout (users who did not get it stay on the old build); for users who already updated, release the previous code as build N+1 from the old commit (fast because the pipeline is automated).

### 18.5 Backup and recovery

| Asset | Backup |
|---|---|
| Git repositories (packages, apps, registry, policies) | GitHub + nightly mirror clone to a second provider/storage (`git clone --mirror`) |
| Cloudsmith packages | Rebuildable from Git tags; optionally nightly sync of the repository to object storage |
| Signing keys | Offline encrypted copies in two places; KMS where used |
| Secrets inventory | Documented list (names, owners, rotation dates), never the values |
| Policy files | Git (source) + CDN (copy) |

---

## 19. Implementation Roadmap

**Team assumed:** 2 Flutter developers, 1 DevOps engineer (part-time, ~50 %), 1 tech lead/reviewer (part-time). Effort is in developer-days (dd) of focused work; calendar time includes review and testing.

| Phase | Objectives | Main tasks | Tools | Deliverables | Depends on | Acceptance criteria | Owner | Effort | Risks |
|---|---|---|---|---|---|---|---|---|---|
| **0. Spike (1 week)** | Prove the risky assumptions | Pub workspace + Melos 8 + hosted sibling deps + publish to Cloudsmith; Renovate against Cloudsmith; `dart_apitool` flags; Cloudsmith plan/quote | Melos, Cloudsmith trial, Renovate | Spike report; go/no-go per assumption marked **[ASSUMPTION]** | — | Each assumption confirmed or an alternative chosen | Tech lead + DevOps | 5 dd | Registry auth quirks |
| **1. Foundation** | Monorepo + first packages | Create repo, rulesets, CODEOWNERS; move `hts_core`, `hts_ui`, `hts_net`, `hts_auth` (+ the 4 existing capability packages); layer check; `HtsModule` composition; showcase app moved to `apps/` | GitHub, Melos, Cloudsmith | Packages 1.0.0 published | 0 | Showcase builds from workspace; packages resolvable from a clean machine with a read token | Flutter devs | 15–20 dd | Hidden coupling in today's `lib/core` |
| **2. Application integration** | Two real apps on packages | Create/migrate `app_a`, `app_b`; `hts-app.yaml`; `hts_tools` (gen_manifest, lock_diff); commit lock files | Flutter, Cloudsmith | Two apps building from published packages | 1 | Both apps run on device with only the modules they list | Flutter devs | 8–12 dd | Migration of existing apps' custom code |
| **3. Platform CI/CD** | Automated validation and releases | `platform-ci.yml`, commit lint, API diff, `release-prepare.yml`, `release-publish.yml`, retry/idempotency | GitHub Actions, Melos, dart_apitool | Release PR → publish works end-to-end | 1 | A fix flows from PR to Cloudsmith with no manual commands; re-run is safe | DevOps + 1 dev | 8–10 dd | Melos version edge cases |
| **4. Central Apps Registry** | Inventory + released state | Registry repo, schemas, Registry Bot App, discovery scan, index builder, backfill | GitHub Apps, Actions | Registry with all apps, development + released state | 2 | Index answers "who uses `hts_auth`" correctly; drift scan runs nightly | DevOps + 1 dev | 6–8 dd | Unknown production commits for backfill |
| **5. Dependency update automation** | Release → PRs in affected apps | Renovate preset, fan-out workflow, lock-diff guard, summaries, merge rules | Renovate, Actions | Automatic PRs only in affected apps | 3, 4 | Releasing `hts_auth` opens PRs in exactly the apps that use it; none elsewhere; no unrelated upgrades | DevOps | 5–7 dd | Renovate private-registry config |
| **6. Application release automation** | Merge → store | Reusable app workflows, signing, Play upload, promotion PRs, registry records | Actions, Play Console, fastlane | Apps release from CI to internal track; promotion via PR | 2, 4 | Build numbers monotonic; manifest verified; registry updated on every step | DevOps + 1 dev | 8–10 dd | Play account/API setup, first-release manual steps |
| **7. Runtime update management** | Safe forced updates | `hts_update` package (manifest, policy client, decision, UI, Play in-app update), policy repo + R2/CDN publish, `hts-policy` CLI, 426 middleware + `hts_net` interceptor | Flutter, R2, backend | Recommended + mandatory updates working end to end | 6 | Offline/failure tests pass; policy cannot be raised before rollout completes | Flutter devs + backend dev | 10–14 dd | Backend changes across existing services |
| **8. Production hardening** | Operate safely | Security review (§17.6), monitoring + alerts, backups/mirrors, runbooks, docs, handover training | All | Runbooks, dashboards, signed-off security checklist | 1–7 | Disaster drills: re-run publish, halt rollout, revert policy, restore from mirror | All | 6–8 dd | Time pressure to skip |

**Total:** about **70–95 developer-days**. With the team above, **≈ 12–16 calendar weeks**:

```mermaid
gantt
    title HTS platform rollout (small team, indicative)
    dateFormat  YYYY-MM-DD
    axisFormat  %d %b
    section Platform
    Phase 0 Spike                 :p0, 2026-12-01, 5d
    Phase 1 Foundation            :p1, after p0, 20d
    Phase 3 Platform CI/CD        :p3, after p1, 10d
    section Apps
    Phase 2 App integration       :p2, after p1, 12d
    Phase 6 App release automation:p6, after p2, 10d
    section Automation
    Phase 4 Apps Registry         :p4, after p2, 8d
    Phase 5 Update automation     :p5, after p4, 7d
    section Runtime
    Phase 7 Update management     :p7, after p6, 14d
    section Operations
    Phase 8 Hardening             :p8, after p7, 8d
```

(Dates are working-day estimates from an assumed start of 1 December 2026; calendar time stretches with holidays and review cycles.)

---

## 20. Open Decisions & Recommendations

### 20.1 Confirmed vs. recommended vs. open

| Confirmed requirements | Recommendations (this document) | Open decisions (HTS) |
|---|---|---|
| Independently versioned shared packages; apps choose packages; affected-apps detection; automatic update PRs; per-app CI; releases via Play or private channel; update policies (BR-1…BR-9) | Monorepo + Melos 8; Cloudsmith; Renovate + fan-out; Git-based registry; static policy on CDN; build-number-based policy; promotion PRs; Managed Play for internal apps | The table below |

### 20.2 Decision table

| # | Decision | Options | Pros / cons (short) | Recommended | Why | If postponed |
|---|---|---|---|---|---|---|
| D1 | GitHub plan | Team / Enterprise | Team: cheap, PR-based approvals. Enterprise: SAML SSO, environment reviewers, audit streaming, 50k min | **Team** now, Enterprise when SSO/compliance needed | Covers all mechanics at ~$4/seat | Blocks Phase 1 |
| D2 | Package repo layout | Monorepo / repo per package | §5.1 | **Monorepo** | Atomic cross-package changes | Blocks Phase 1 |
| D3 | Registry vendor & plan | Cloudsmith / OnePub / self-hosted / Git tags | §15.3 | **Cloudsmith** (quote needed) | Native Dart, immutability, service accounts | Blocks Phase 1 publishing |
| D4 | Versioning model | Independent / fixed | Independent avoids pointless app updates | **Independent** | Matches "apps take only what they need" | Hard to change later |
| D5 | Release trigger | Release PR / release on every merge | Release PR batches and reviews | **Release PR** | Human check of bumps | Phase 3 |
| D6 | Registry implementation | Git / PostgreSQL / hybrid | §8.2 | **Git hybrid**, Postgres later | Cheapest accurate option | Phase 4 |
| D7 | Sync frequency | On push + nightly / nightly only | Push-based is fresher | **On push + nightly reconciliation** | Fan-out accuracy | Fan-out may miss apps |
| D8 | Transitive tracking | Direct only / direct + transitive | Transitive needed for `hts_core` fixes | **Both, from `pubspec.lock`** | Correct impact analysis | Missed affected apps |
| D9 | Update PR tool | Renovate / Dependabot / custom | §9.1 | **Renovate** | Instant targeting, rich rules | Phase 5 |
| D10 | Auto-merge | Never / patch with conditions | §9.6 | **Opt-in per app, patch only, all gates** | Speed without risk | Manual merges (slower) |
| D11 | Package release approval | 1 / 2 reviewers | — | **2 for Release PRs** | Releases affect many apps | — |
| D12 | Distribution | Play / Managed Play / HTS server | §13.8 | **Play**; **Managed Play** for internal apps; HTS server only if no Play | Lowest operational risk | HTS server is the largest optional build item |
| D13 | Policy store | CDN files / backend API / Firebase RC | §13.1 | **CDN files in Git** | Reviewed, audited, ~free | Phase 7 |
| D14 | Manifest format | Dart const / JSON asset | Const is tamper-resistant, can't be missing | **Dart const + JSON copy for CI** | §12.3 | Phase 6 |
| D15 | Offline behaviour | Fail open / fail closed | Fail closed risks locking out all users | **Fail open + cache + server 426** | Availability | Inconsistent UX per app |
| D16 | Token management | GitHub Apps + service accounts / PATs | §17.1 | **Apps + service accounts** | Least privilege, no personal dependency | Security debt |
| D17 | Monitoring & notifications | Crashlytics / + Sentry; Slack / Teams | — | **Crashlytics + existing chat** | Free | Rollout gates have no data |
| D18 | Rollback strategy | Halt + fix forward | — | **Halt + fix forward; policy revert** | Only options Play allows | — |
| D19 | iOS in scope? | Yes / later | macOS minutes, Apple fee | Decide per app | Cost differs | Budget unclear |
| D20 | Code push | Shorebird / none | §13.9 | **Later, if needed** | Additive | None |

---

## 21. Final End-to-End Workflow

The same flow as Diagram 7, as a checklist with owners and the artifact produced at each step.

| # | Step | Owner | Output |
|---|---|---|---|
| 1 | Change `hts_auth`, open PR with Conventional Commit title | Platform dev | PR |
| 2 | Platform CI validates changed + dependent packages | GitHub Actions | Green checks, API-diff report |
| 3 | Review and squash-merge | CODEOWNERS | Commit on `main` |
| 4 | Run `release-prepare` | Release manager | Release PR with versions + changelogs |
| 5 | Approve and merge Release PR | 2 reviewers | Version bump on `main` |
| 6 | `release-publish`: publish, verify, tag, GitHub Release | GitHub Actions | `hts_auth 1.2.1` in Cloudsmith, tag `hts_auth-v1.2.1` |
| 7 | Dispatch "package released" | GitHub Actions | Event |
| 8 | Fan-out finds affected apps in the registry | GitHub Actions | List: `app_a`, `app_b` |
| 9 | Renovate opens/updates PRs only there | Renovate | Update PRs |
| 10 | Each app's CI validates | GitHub Actions | Green/red per app |
| 11 | Review/auto-merge per policy | App owners | Commit on app `main` |
| 12 | App release CD: manifest, build N, sign, upload to internal track, record | GitHub Actions | AAB on Play internal; registry record `internal` |
| 13 | QA, then promotion PR → staged rollout → 100 % | QA, release manager | Registry record `completed` |
| 14 | `hts-policy propose` → policy PR → approve → publish | Release manager + security/app owner | Policy `minimumSupportedBuild = N` (only for completed apps) |
| 15 | Users open the app → recommended or forced update → install build N | Users | Installed build N with `hts_auth 1.2.1` in its manifest |
| 16 | Old builds calling the API receive 426 → force-update screen | HTS backend | No unsupported build can use the backend |

---

## 22. Glossary

| Term | Meaning |
|---|---|
| **AAB** | Android App Bundle: the upload format for Google Play; Play generates device-specific APKs from it. |
| **APK** | Android Package: the installable file. Used directly in private distribution. |
| **API diff** | Comparison of a package's public API between versions to detect breaking changes. |
| **App Manifest** | Generated description of a build (app, build number, `hts_*` versions), embedded in the app (§12). |
| **Build number / versionCode** | Integer that must increase with every Android release; the update policy compares it. |
| **CODEOWNERS** | GitHub file assigning required reviewers per path. |
| **Conventional Commits** | Commit message convention (`fix:`, `feat:`, `!` for breaking) used to propose version bumps. |
| **Constraint** | Version range in `pubspec.yaml` (e.g. `^1.2.0` = `>=1.2.0 <2.0.0`). |
| **CD / CI** | Continuous Delivery / Continuous Integration. |
| **CDN** | Content Delivery Network: caches files close to users. |
| **EMM / MDM** | Enterprise Mobility / Mobile Device Management: manages company devices; enables Managed Google Play. |
| **Fan-out** | The step that turns one package release into actions in each affected app. |
| **GitHub App** | Non-personal GitHub identity with fine-grained, short-lived tokens. |
| **HTTP 426** | "Upgrade Required" status used by HTS backends to reject unsupported app builds. |
| **Lock file (`pubspec.lock`)** | Exact resolved versions of all dependencies; the truth about what a build contains. |
| **Managed Google Play** | Private Play distribution for an organization's managed devices. |
| **Melos** | Tool for managing Dart/Flutter monorepos (scripts, filters, versioning). |
| **Monorepo** | One repository holding several packages. |
| **OSV** | Open Source Vulnerabilities database and scanner. |
| **Play App Signing** | Google holds the app signing key; developers upload with a separate upload key. |
| **Pub workspace** | Dart feature: several packages share one resolution and lock file in a monorepo. |
| **Registry (Central Apps)** | HTS inventory of apps, channels and released package sets (§8). |
| **Registry (package)** | Server hosting package versions (Cloudsmith). |
| **Release PR** | PR that contains only version bumps and changelogs, reviewed before publishing. |
| **Renovate** | Open-source bot that opens dependency-update PRs. |
| **Retraction** | Marking a published package version as "do not use" without deleting it. |
| **SemVer** | Semantic Versioning: MAJOR.MINOR.PATCH. |
| **Staged rollout** | Releasing to a percentage of production users first. |
| **Transitive dependency** | A dependency of a dependency. |
| **Update Policy Service** | Runtime source of min/latest builds and messages per app (§13). |

---

## 23. Official References & Documentation Links

**Dart & Flutter**
- Dart pub workspaces: https://dart.dev/tools/pub/workspaces
- `dart pub` commands (get, upgrade, add, token, publish): https://dart.dev/tools/pub/cmd
- Custom package repositories and `hosted:` dependencies: https://dart.dev/tools/pub/custom-package-repositories
- Package versioning and constraints: https://dart.dev/tools/pub/versioning
- Pubspec (incl. `publish_to`, `resolution`): https://dart.dev/tools/pub/pubspec
- Flutter build modes, obfuscation: https://docs.flutter.dev/deployment/obfuscate
- Android deployment (signing, versionCode): https://docs.flutter.dev/deployment/android
- Melos: https://pub.dev/packages/melos (docs: https://melos.invertase.dev)
- dart_apitool: https://pub.dev/packages/dart_apitool

**Registry & automation**
- Cloudsmith Dart repositories: https://docs.cloudsmith.com/formats/dart-repository
- Cloudsmith billing: https://docs.cloudsmith.com/support/billing
- Renovate pub manager: https://docs.renovatebot.com/modules/manager/pub/
- Renovate Dart datasource: https://docs.renovatebot.com/modules/datasource/dart/
- Renovate GitHub Action: https://github.com/renovatebot/github-action
- Dependabot supported ecosystems: https://docs.github.com/en/code-security/dependabot/ecosystems-supported-by-dependabot/supported-ecosystems-and-repositories
- Dependabot private registries (`pub-repository`): https://docs.github.com/en/code-security/dependabot/working-with-dependabot/configuring-access-to-private-registries-for-dependabot

**GitHub**
- Reusable workflows: https://docs.github.com/en/actions/sharing-automations/reusing-workflows
- Environments (plan availability of reviewers): https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments
- Rulesets: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets
- GitHub Apps tokens in Actions: https://github.com/actions/create-github-app-token
- Actions billing: https://docs.github.com/en/billing/concepts/product-billing/github-actions

**Google Play & Android**
- Play Console tracks and staged rollouts: https://support.google.com/googleplay/android-developer/answer/9859348
- Play App Signing: https://support.google.com/googleplay/android-developer/answer/9842756
- In-app updates (Play Core): https://developer.android.com/guide/playcore/in-app-updates
- Managed Google Play private apps: https://support.google.com/googleplay/work/answer/6145139
- Play Integrity API: https://developer.android.com/google/play/integrity
- APK signature scheme v3 (key rotation): https://source.android.com/docs/security/features/apksigning/v3
- `in_app_update` Flutter plugin: https://pub.dev/packages/in_app_update

**Pricing sources (checked 2026-11-08)**
- GitHub: https://github.com/pricing · runner rates: https://docs.github.com/en/billing/reference/actions-runner-pricing · 2026 changes: https://github.com/resources/insights/2026-pricing-changes-for-github-actions · Advanced Security: https://github.com/security/advanced-security
- Cloudsmith: https://cloudsmith.com/pricing
- Google Play registration: https://support.google.com/googleplay/android-developer/answer/6112435
- Apple Developer Program: https://developer.apple.com/support/enrollment/
- Firebase: https://firebase.google.com/pricing
- Cloudflare R2: https://developers.cloudflare.com/r2/pricing/
- AWS S3: https://aws.amazon.com/s3/pricing/
- Supabase: https://supabase.com/pricing · Neon: https://neon.com/pricing
- Sentry: https://sentry.io/pricing/ · Slack: https://slack.com/pricing · Snyk: https://snyk.io/plans/ · Shorebird: https://shorebird.dev/pricing

---

### Consistency review (performed before publication)

| Check | Result |
|---|---|
| Diagrams vs. text: publishing only from `main` after Release PR approval; promotion via PR; policy raised only after `completed` | Consistent in §6.4, §10, §11.3, §13.7, Diagrams 3, 5, 7 |
| Phones never contact Cloudsmith/registry | Consistent in §3, §8.7, §13, Diagrams 1, 6, 7 |
| Melos version (8) and config location (root `pubspec.yaml`) | Consistent in §5, §10 |
| One rolling Renovate group per app for HTS packages; one dispatch per release | Consistent in §9, §10.5, Diagram 4 |
| Registry states (development vs released) | Consistent in §8, §9, §11, §13.7 |
| Prices: only official-source figures used in totals; Cloudsmith paid tier excluded and flagged | §16 |
| Items still to verify in the Phase 0 spike | All places marked **[ASSUMPTION]** |
