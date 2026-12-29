---
seo_title: "Mason project brick for Flutter apps"
description: "Scaffold the Flutter RxDart Base architecture onto an existing Flutter project using Mason, including configuration, generated files and verification."
---

# `project` Brick

Scaffolds a complete, production-grade Flutter architecture onto an **already-created** Flutter project.

**Supported toolchain:** Flutter ≥ 3.47.8 (Dart ≥ 3.13.7): older SDKs ship the `dart:io` eMudhra TLS issue ([GHSA-frr6-h895-5pxp](https://github.com/dart-lang/sdk/security/advisories/GHSA-frr6-h895-5pxp)) and skip the golden-rule lints. On a machine with another Flutter, pin it per project with FVM (`fvm use 3.50.0`). CI tests the minimum (3.47.8) and the latest stable (3.50.0). With the harness enabled, generated REST projects pin the 0.7.0 analyzer plugin, which checks feature dependency direction as well as the existing eight rules.

---

## 📋 Usage

From inside your Flutter project directory (e.g. created via `flutter create my_app`):

```bash
mason make project
```

### Prompted Variables

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `project_name` | String | Project name in `snake_case` (must match `flutter create` name) | `my_app` |
| `android_package_name` | String | Android reverse-domain package identifier | `com.example.myapp` |
| `ios_bundle_id` | String | iOS bundle identifier (defaults to `android_package_name` if blank) | `com.example.myapp` |
| `include_harness` | Boolean | Scaffold the [AI Agent Harness](harness.md) (`AGENTS.md`, `CLAUDE.md`, `scripts/agent/`, analyzer-enforced golden rules) | `true` (default) |
| `include_secure_storage` | Boolean | Generate platform-protected credential storage | `false` (default) |

---

## 🏗️ What Gets Generated

- **`lib/redux/`**: `AppState`, `AppAction`, reducer, `AppStore` hydration, logging & persistence middleware.
- **`lib/networking/`**: `ApiBaseHelper`, `DioClient` (default `dart:io` adapter; native stack opt-in), 4-interceptor chain, sealed `ApiException`, sealed `ApiResponse<T>`. `ApiBaseHelper` maps Dio cancellation to `RequestCancelledException`, even for an injected client without the interceptor chain.
- **`lib/resources/`**: Design tokens (`ResColors`, Material 3 `AppTypography` with `.sp` from `adaptive_units`) and `AppBreakpoints` / `WindowSize` (Material 3 window size classes).
- **`lib/utils/`**: Design system & shared components:
  - `widgets/ui/`: Stateless primitives (`AppCard`, `AppEmptyState`, `AppErrorState`, `AppLoadingState`, `AppResponseBuilder`, `AppScaffold`, `AppContentWidth` (readable width on tablets), `CommonButton`, and barrel export `ui_components.dart`).
  - `widgets/view/`: RxDart BLoC-driven components upholding Rule 3 (`AppTextFormField` with `AppTextFormFieldBloc`, `AppDialog` with `AppDialogBloc`).
  - `router/`, `common_utils.dart`, `show_message.dart` toasts, context & string extensions.
- **`lib/features/`**: The home for your actual app features (generated via `mason make bloc`).
- **`lib/services/`**: Notification and device info stubs.
- **`lib/l10n/`**: Localization setup (`app_en.arb`, `app_hi.arb`, `l10n.yaml`).
- **`lib/main.dart`**: Complete entry point with Redux hydration, `MaterialApp.router` on `AppRouter.router` (go_router), `adaptive_units`' `AdaptiveUnitsApp` (phone design below 600dp, 1:1 above, rebuilds on resize), and Toastification. Material widgets come from `material_ui` (`package:material_ui/material_ui.dart`), the package Flutter is moving them into.

---

## ⚙️ Hook Execution Summary

Dependencies such as `dio`, `redux`, `rxdart`, `flutter_localizations`, and the one-shot package rename dev-dependency ship pre-declared in `__brick__/pubspec.yaml`.
The hook can insert local package overrides for workspace development when sibling package directories exist; otherwise the declared Git dependencies are used.

### `post_gen.dart`
- Runs `flutter pub get`.
- Runs `flutter gen-l10n` to generate localization classes from the scaffolded ARB files.
- When `android/` exists, runs package rename via `change_app_package_name` using `android_package_name`.
- Attempts to remove the one-shot `change_app_package_name` development dependency after use.
- When `ios/` exists, updates `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj` (or warns if missing). Web/desktop-only projects skip mobile-only steps cleanly.
- If `include_harness` is true (default), runs `mason make harness --project_name <name>` to
  scaffold the AI Agent Harness. Non-fatal if it fails — prints a note that it can be installed
  anytime via `mason make harness`.

See [`CHANGELOG.md`](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/project/CHANGELOG.md) for version history.

### Accessibility regression tests

Version 2.3.3 adds a focused `flutter test test/semantics_regression_test.dart` suite covering busy/disabled actions, field names and password visibility, distinct card controls, keyboard focus, live status, localized semantics and intentionally merged actions. It complements the existing accessibility tests; verify native assistive technology separately.

Run `flutter test test/a11y_test.dart` in the generated REST app to exercise
accessible component configuration, mobile/tablet layouts at 200% text scaling,
password reveal/hide semantics, Hindi label translations and intentionally failing
guideline fixtures. These are focused regression tests, not whole-app WCAG
certification. The contrast fixture uses an explicit dark background and white
foreground, not the default palette. The verifier builds test assets because
real taps can activate the Material 3 ink sparkle shader. An independent Hindi
showcase run exposed
a missing MaterialLocalizations delegate; whole-screen Hindi accessibility is
not verified here.
