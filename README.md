<p align="center">
  <img src="docs/assets/base_logo.png" width="84" alt="Flutter RxDart Base" />
</p>

<h1 align="center">Flutter RxDart Base</h1>

<p align="center">
  <strong>Opinionated Omakase Flutter Architecture — Mason Bricks, Analyzer-Enforced Golden Rules, Zero-Dep Packages, and an AI Agent Harness.</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50.0%2B-02569B?logo=flutter" alt="Flutter 3.50.0+"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart" alt="Dart 3.14+"></a>
  <a href="https://pub.dev/packages/mason_cli"><img src="https://img.shields.io/badge/Mason-bricks-blue" alt="Mason Bricks"></a>
  <a href="docs/packages/redux_rxdart_lints.md"><img src="https://img.shields.io/badge/architecture-analyzer_enforced-green" alt="Analyzer Enforced"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-purple" alt="License: MIT"></a>
</p>

---

Choose one of two independent Flutter project generators — **REST** or **GraphQL** — with the same opinionated **Redux** session, per-screen **RxDart BLoC**, shared reactive services, responsive UI, and analyzer-enforced architecture. Each base owns its own networking stack and setup; do not combine them.

---

## ⚡ Quick Start: choose one base

### REST base (existing project brick)

```bash
# 0. Prerequisites: Flutter >= 3.47.8 (Dart >= 3.13.7) and Mason CLI
dart pub global activate mason_cli

# 1. Install the bricks (once per machine)
mason add -g project --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/project
mason add -g bloc    --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/bloc
mason add -g harness --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/harness

# 2. Create an app and apply the architecture
flutter create my_app && cd my_app
mason make project      # asks for project name, app ids, harness (Y), and secure storage (N)

# 3. Add a screen: scaffolds the feature (then add its GoRoute in app_router.dart)
mason make bloc --feature_name profile

# 4. Check everything: format, analyze, architecture lints, tests
dart scripts/agent/verify.dart
```

`flutter run` works straight away and opens a showcase screen. Without the harness, use `mason make bloc` and add the route by hand.

### GraphQL base (independent full project)

For a GraphQL server, choose the standalone [GraphQL Base brick](docs/bricks/graphql.md) instead of the REST generator. Start in an empty folder; do not run the project, bloc or harness brick first.

```bash
dart pub global activate mason_cli
mason add -g graphql --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/graphql
mkdir my_graphql_app && cd my_graphql_app
mason make graphql --project_name my_graphql_app --android_package_name com.example.mygraphqlapp --ios_bundle_id com.example.mygraphqlapp --include_secure_storage true --on-conflict overwrite
dart scripts/agent/verify.dart
flutter run
```

The GraphQL base independently scaffolds the complete Flutter app, uses the same Redux/RxDart conventions, and replaces the networking and data path with typed GraphQL auth, queries and mutations.

---

## 📦 What's in the Box

### Mason Bricks
| Brick | Version | Usage | What It Gives You |
|---|---|---|---|
| [`project`](docs/bricks/project.md) | `2.3.3` | `mason make project`, once | Redux session store, Dio client with 4 interceptors, typed `ApiException`, `go_router`, design tokens & `WindowSize`, UI kit, l10n (`en`, `hi`), showcase screen, Day-1 README, starter CI |
| [`bloc`](docs/bricks/bloc.md) | `1.3.2` | `mason make bloc`, per screen | RxDart BLoC, transport-only repo, defensive model, page, content widget, and 10 BLoC tests |
| [`harness`](docs/bricks/harness.md) | `3.4.5` | installed by `project` | `AGENTS.md`, 7 progressive-disclosure skills, opt-in `ai_tool` choice, `.claude/settings.json` guardrails, `specs/`, `verify.dart` (env + l10n + coverage), opt-in intent gate |
| [`graphql`](docs/bricks/graphql.md) | `0.1.1` | standalone `mason make graphql` in empty folder | Complete GraphQL-first project, Redux, RxDart, auth/query/mutation, adaptive UI, tests and agent contract |

### First-Party Packages (with Native `skills@` AI Skills)
| Package | Version | Purpose | Highlights |
|---|---|---|---|
| [`adaptive_units`](packages/adaptive_units/README.md) | `0.0.1-beta.1` | Any-screen responsive sizing & layout | Zero external deps (`widgets.dart` only), `AdaptiveUnitsApp.anyScreen`, `AdaptivePane`, `AdaptiveRowColumn`, `AdaptiveMaxWidth`, `.w`/`.h`/`.r`/`.sp` + `context.*` |
| [`snap_logger`](packages/snap_logger/README.md) | `0.0.3` ([pub.dev](https://pub.dev/packages/snap_logger)) | Console logging & Dio HTTP inspector | Colorized emoji logs, boxed stack traces, instant `curl` generation, Android logcat truncation protection |
| [`redux_rxdart_lints`](packages/redux_rxdart_lints/README.md) | `0.7.0` | Custom Dart Analyzer plugin | Enforces 9 architectural Golden Rules at `dart analyze` / IDE time |

Install agent skills for all packages in one command (Dart 3.14+ / Flutter 3.50+):

```bash
dart run skills@ get --all
```

---

## 🏗️ REST architecture in one minute (existing project brick)

Both bases follow the same state ownership and UI conventions. The original REST base uses the following networking chain; the independent GraphQL flow is documented in [GraphQL Base](docs/bricks/graphql.md).

- **Redux holds only the session**: auth token, user data, locale, theme mode — persisted to disk across cold restarts.
- **Domain Services hold cross-screen reactive state**: live badge counts, multi-step wizard state, and real-time feeds live in `lib/services/` exposing `StreamController.broadcast()`.
- **Each screen owns one RxDart BLoC**: fetching, forms, search, pagination — created and disposed by the page.
- **Dio does the networking**: behind `ApiBaseHelper` through a fixed 4-interceptor chain (`Auth → Platform → Retry → ErrorMapping`). Every failure is a sealed `ApiException` (13 subtypes), bound via `AppResponseBuilder<T>`.
- **Declarative navigation**: `go_router` centralized in `lib/utils/router/app_router.dart` (`AppRouter.navigatorKey` for out-of-tree navigation).

```text
Page ──stream──▶ BLoC ──await──▶ Repo ──▶ ApiBaseHelper ──▶ Dio + 4 interceptors
                 parses JSON     returns the raw Map
Page ──stream──▶ Domain Services (broadcast streams for cross-screen counters & live feeds)
Page dispatches to Redux only when the session changes (sign-in, profile, logout)
```

A feature is one self-contained folder:

```text
lib/features/profile/
├── bloc/profile_bloc.dart              # state and logic; public streams end in $
├── repo/profile_repo.dart              # HTTP only, returns the raw Map
├── model/profile_model.dart            # defensive fromJson
├── widgets/profile_content_widget.dart # draws the parsed model
└── profile_page.dart                   # owns the BLoC, renders with AppResponseBuilder
```

The architecture lints reject JSON parsing in repos, `setState` in feature widgets, RxDart in UI widgets, unclosed subjects, and direct feature-layer dependency violations. All 16 golden rules live in the generated `AGENTS.md` and are explained in [Architecture](docs/architecture.md).

---

## 🤖 The AI Agent Harness (v3.4.5)

Engineered for coding agents (Antigravity, Claude Code, Cursor, Codex, Copilot) using **one generalist agent + progressive-disclosure skills** with zero harness bookkeeping:

1. **🎯 Progressive-Disclosure Skills (`.agents/skills/`)**: Portable `agentskills.io` skills load only when a task matches — zero re-teaching tax and zero subagent spawning overhead.
2. **📋 Git-Tracked Task Specs (`specs/`)**: Lightweight feature contracts replace stale memory files so engineers and AI always know what is pending.
3. **🛡️ Path-Scoped Rules**: `.claude/rules/` & `.cursor/rules/` cost **0 baseline tokens** and load only when matching layers are edited.
4. **🧪 Flutter-Native Testing (`test/` + `integration_test/`)**: Unit/BLoC/widget tests plus Flutter `integration_test/` journeys — no external binaries required.
5. **⚡ Lean Quality Gate (`scripts/agent/verify.dart`)**: One cross-platform Dart script for `format` → `flutter analyze --fatal-infos` → `flutter test`.

Try: *"Add a profile screen for `GET /me`; the Postman collection is in `docs/`."* More in [the harness docs](docs/bricks/harness.md).
### Upgrading the Harness in an App

Harness generation is scaffolding, not an automatic application upgrade. To upgrade an existing app:

1. Commit or back up your app's current changes.
2. Review the relevant [harness changelog](bricks/harness/CHANGELOG.md).
3. Create a throwaway Flutter app and scaffold the desired current harness there.
4. Compare the generated harness files with your existing app and selectively adopt changes, preserving project-specific rules, settings, identifiers, and configuration.
5. Update dependencies deliberately, inspect the lockfile, and run the analyzer and tests.

See the [harness upgrade guidance](docs/bricks/harness.md#upgrade-guidance) and [compatibility and upgrades](docs/compatibility.md) for details.

---

## 📚 Documentation
- [Architecture](docs/architecture.md) — layers, state rules, networking, trade-offs
- Bricks: [`project`](docs/bricks/project.md) · [`bloc`](docs/bricks/bloc.md) · [`harness`](docs/bricks/harness.md) · [`graphql`](docs/bricks/graphql.md)
- Packages: [`adaptive_units`](docs/packages/adaptive_units.md) · [`snap_logger`](docs/packages/snap_logger.md) · [`redux_rxdart_lints`](docs/packages/redux_rxdart_lints.md)
- [AI Harness Research](docs/ai-harness-rnd.md) · [Roadmap](docs/roadmap.md) · [Contributing](docs/contributing.md)

---

## 🤝 Contributing & Agent Workflow

New or returning contributors: [start with the contributing guide](CONTRIBUTING.md), then browse [good first issues](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22) or [help wanted](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22). If no task fits, propose a focused issue rather than opening an unrelated PR.

- Every template change bumps its brick's version and `CHANGELOG.md`, and CI generates and tests a real app.
- **Maintainer AI Agents**: Must work in an isolated branch (`agent/<agent>/<task-slug>`) or `git worktree` (never directly on `main`) and follow `.agents/skills/base-maintainer/SKILL.md`. See [Contributing](docs/contributing.md).

## 🙌 Contributors

A big thank-you to everyone who helps improve this project, from fixing docs to testing real Flutter apps.

<!-- -8<- [start:community-contributors] -->

| Contributor | Contribution |
|---|---|
| [@waleedirfan2006-arch](https://github.com/waleedirfan2006-arch) | Corrected the Snap Logger and harness versions, and clarified the supported harness upgrade workflow ([#103](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/pull/103)). |

<!-- -8<- [end:community-contributors] -->

See the [community contributors page](docs/contributors.md) and the [full contributor history](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/graphs/contributors).

Want to contribute next? Read [CONTRIBUTING.md](CONTRIBUTING.md) and pick an [open issue](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues). Documentation, reproducible bug reports, tests and small fixes are all welcome.

---

Released under the [MIT License](LICENSE).
