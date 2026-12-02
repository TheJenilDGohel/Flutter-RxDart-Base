# Flutter RxDart Base

Generate a Flutter app with one fixed architecture (Redux for the session, one RxDart BLoC per screen, Dio for networking), lint rules that enforce it, and an AI agent harness that teaches coding agents to follow it.

[![Flutter](https://img.shields.io/badge/Flutter-3.47.8%2B-02569B?logo=flutter)](https://flutter.dev)
[![Mason](https://img.shields.io/badge/Mason-bricks-blue)](https://pub.dev/packages/mason_cli)
[![Lints](https://img.shields.io/badge/architecture-analyzer_enforced-green)](packages/redux_rxdart_lints.md)

---

## Quick start

```bash
# 0. Prerequisites: Flutter >= 3.47.8 (Dart >= 3.13.7) and Mason CLI
dart pub global activate mason_cli

# 1. Install the bricks (once per machine)
mason add -g project --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/project
mason add -g bloc    --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/bloc
mason add -g harness --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/harness

# 2. Create an app and apply the architecture
flutter create my_app && cd my_app
mason make project      # asks for the project name, app ids, harness (Y) and secure storage (N)

# 3. Add a screen: scaffolds the feature and wires its route
dart scripts/agent/wire_route.dart profile

# 4. Check everything: format, analyze, architecture lints, tests
dart scripts/agent/verify.dart
```

`flutter run` works straight away and opens a showcase screen. Without the harness, use `mason make bloc` and add the route by hand.

---

## What's in the box

| | Version | How you use it | What it gives you |
|---|---|---|---|
| [`project`](bricks/project.md) | `2.1.3` | `mason make project`, once | Redux session store, Dio client with 4 interceptors, typed errors, go_router, design tokens and window size classes, UI kit, l10n (en, hi), showcase screen |
| [`bloc`](bricks/bloc.md) | `1.3.0` | `mason make bloc`, once per screen | BLoC, repo, model, page, content widget and 7 passing BLoC tests |
| [`harness`](bricks/harness.md) | `3.0.0` | installed by `project` | `AGENTS.md`, progressive-disclosure skills, Cursor/Claude path rules, contract ingestion, storage recipes, pure-Dart quality gates, lessons loop |
| [`redux_rxdart_lints`](packages/redux_rxdart_lints.md) | `0.6.1` | wired in by `project` | Turns eight golden rules into analyzer diagnostics |
| [`adaptive_units`](packages/adaptive_units.md) | `0.0.1-beta.1` | dependency of `project` | Any-screen responsive sizing, `AdaptivePane`, `AdaptiveRowColumn`, `AdaptiveMaxWidth` |
| [`snap_logger`](packages/snap_logger.md) | `1.0.0` | dependency of `project` | Snappy console logs, Dio network interceptor with cURL, safe Android printing |

---

## The architecture in one minute

- **Redux holds only the session**: auth token, user data, locale. It's persisted and survives restarts. Nothing else goes there.
- **Each screen has one RxDart BLoC** for everything it shows: fetching, forms, search, paging. The page creates it and disposes it.
- **Dio does the networking** behind `ApiBaseHelper`, through a fixed chain: auth → platform → retry → error mapping. Every failure is a typed `ApiException`, and screens receive a sealed `ApiResponse<T>` (initial, loading, success, or error with retry).

```
Page ──stream──▶ BLoC ──await──▶ Repo ──▶ ApiBaseHelper ──▶ Dio + interceptors
                 parses JSON     returns the raw Map
Page dispatches to Redux only when the session changes (sign-in, profile, logout)
```

A feature is one folder:

```
lib/features/profile/
├── bloc/profile_bloc.dart              # state and logic; public streams end in $
├── repo/profile_repo.dart              # HTTP only, returns the raw Map
├── model/profile_model.dart            # defensive fromJson
├── widgets/profile_content_widget.dart # draws the parsed model
└── profile_page.dart                   # owns the BLoC, renders with AppResponseBuilder
```

The architecture lints (in the IDE and in `verify.dart`) reject parsing in repos, `setState` in feature widgets, RxDart in widgets, and ScreenUtil sizes in private widgets. All 15 golden rules are in the generated `AGENTS.md`, and the design is explained in [Architecture](architecture.md).

---

## The Opinionated AI Agent Setup (Harness v3.0.0)

This repository couples architecture with a lean **AI Agent Harness** built around **one generalist agent + progressive-disclosure skills** (no subagent spawning tax, no TypeScript hook plugins, no external test binaries):

### 1. 🎯 Progressive-Disclosure Skills & Path-Scoped Rules
- **Skills (`.agents/skills/`)**: Portable `agentskills.io` skills (`add-feature`, `add-endpoint`, `manage-state`, `build-ui`, `write-tests`, `fix-bug`, `evolve-harness`, `flutter-senior-dev`) load only when matching tasks run.
- **Path-Scoped Rules (`.claude/rules/`, `.cursor/rules/`)**: Layer standards (`bloc`, `ui`, `endpoints`, `testing`) cost **0 baseline tokens** and load only when matching paths are edited.

### 2. 🧪 Flutter-Native Testing (`test/` + `integration_test/`)
Replaces external device-test binaries with standard `flutter test` for unit/BLoC/widget tests and Flutter's `integration_test/` package for end-to-end user journeys.

### 3. 📚 Production Repository Recipes
Codifies production-grade patterns in `.agents/skills/add-endpoint/repo-recipes.md`:
- Standard CRUD with defensive query filtering (`_sanitizeFilters`).
- Capability mixins (`SoftDeletableRepoMixin`, `ActiveToggleRepoMixin`).
- Multipart file and media uploads (`UploadMediaRepoMixin`).
- Bulk and unpaginated fetches (`all=true` with batching fallback).
- Binary streaming and PDF document downloads.
- Cache-aside repositories with in-memory TTL.

### 4. 🧠 Tiered Memory & Learning Model
Eliminates ceremonial task close-out blockers in favor of a layered memory architecture:
1. **Tier 1 (Ambient)**: Claude Code Auto-Memory (`MEMORY.md` + Auto-Dream) for ambient personal learning across sessions.
2. **Tier 2 (Path-Scoped Rules)**: Layer and API facts in `.claude/rules/*.md`, loaded only when matching files are touched.
3. **Tier 3 (Lint or Test)**: Anything checkable becomes a lint or a test, not prose.
4. **Tier 4 (Permanent Team Rules)**: Repository-wide non-negotiables in `AGENTS.md` §7.
5. **Tier 5 (Offline CLI)**: `scripts/agent/learn.dart` runs one loop: lesson, seen twice, rule line or lint, delete the lesson.

Try: *"Add a profile screen for `GET /me`; the Postman collection is in `docs/`."* More in [the harness docs](bricks/harness.md).

---

## Upgrading the harness in an app

```bash
dart scripts/agent/upgrade.dart
```

It renders the latest release, updates only harness files, and keeps your memory, lessons, own scripts and project rules. On 1.7.0 or older, install the new `upgrade.dart` first; see [Upgrading from 1.7.0 or older](bricks/harness.md#upgrading-from-170-or-older).

---

## Documentation

- [Architecture](architecture.md): layers, the state rule, networking, trade-offs
- Bricks: [`project`](bricks/project.md) · [`bloc`](bricks/bloc.md) · [`harness`](bricks/harness.md) · lints: [`redux_rxdart_lints`](packages/redux_rxdart_lints.md)
- [AI harness research](ai-harness-rnd.md): why the harness works the way it does
- [Roadmap](roadmap.md) · [Contributing](contributing.md)

## Contributing

Every template change bumps its brick's version and CHANGELOG, and CI generates a real app to test it: see [Contributing](contributing.md). AI agents working on this repository should use the `base-maintainer` skill in `.agents/skills/base-maintainer/`.

Released under the [MIT License](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/LICENSE).
