---
seo_title: "Flutter RxDart Base quick start"
description: "Install the supported Flutter and Dart toolchain, activate Mason, generate a starter app, run the showcase and scaffold your first screen."
---

# Get started

Create a real app, run the showcase, scaffold a screen and verify the result. The base is a **Mason workspace**, not a runtime Flutter SDK or a replacement for Flutter itself.

## 1. Check your toolchain

| Tool | Requirement |
| --- | --- |
| Flutter | 3.47.8 or newer; repository FVM pin 3.50.0 |
| Dart | 3.13.7 or newer for the generated app |
| Mason CLI | The bricks declare `>=0.1.0-dev.52 <0.2.0` |
| Git | Needed to fetch the bricks and Git dependencies |

```bash
flutter --version
dart --version
git --version
dart pub global activate mason_cli
mason --version
```

If your Dart cache bin directory is not on PATH, follow the [official Dart global packages guide](https://dart.dev/tools/pub/cmd/pub-global). For exact supported SDKs, see [compatibility](compatibility.md).

## 2. Register the bricks

Run these from a terminal with Git and Mason on PATH.

```bash
mason add -g project --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/project
mason add -g bloc --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/bloc
mason add -g harness --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/harness
```

## 3. Create the app

```bash
flutter create my_app
cd my_app
mason make project
```

The project brick prompts for the existing project name, Android package ID, optional iOS ID, optional harness (default yes), and secure token storage (default no). The hook resolves dependencies, generates localization files, applies platform identifiers where present, and attempts to scaffold the harness. If the harness could not be registered or generated, the hook keeps the app and prints what to do next.

!!! warning "Run once, in a clean Flutter app"
    This brick generates application files and changes project identifiers. For an existing app, start from a clean Git branch and review conflicts before applying it. Do not blindly overwrite working features.

## 4. Run the showcase

```bash
flutter run
```

The generated entry point loads `.env`, hydrates the Redux session before `runApp`, then opens the showcase via `AppRouter.router`. The showcase demonstrates the design system; it is not a connected backend or a completed product.

The generated `.env` is an **asset bundled into the app**. Set `BASE_URL` to your API base URL. Do not put privileged secrets in a client app.

## 5. Add your first feature

```bash
mason make bloc --feature_name profile
```

This writes the feature and its tests. It does **not** automatically register the route in current main, so add `Routes.profile` and a `GoRoute` as demonstrated in the [first feature guide](guides/first-feature.md). The repository endpoint and model are placeholders until you adapt them to a real backend contract.

## 6. Verify the generated app

With the optional harness installed:

```bash
dart scripts/agent/verify.dart
```

Without the harness, run the checks directly:

```bash
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

The harness also checks tracked environment files and localization parity, and warns if golden-rule lints are unavailable. A successful run on an old SDK can mean the lints did not load; read the final gate output.

Next: [build a feature](guides/first-feature.md), [understand state ownership](guides/state.md), or [troubleshoot a failed step](guides/troubleshooting.md).
