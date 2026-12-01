# Flutter RxDart Base

Generate a Flutter app with one fixed, **Omakase** architecture (Redux for session persistence, one RxDart BLoC per screen, domain broadcast services for cross-screen state, Dio for networking), lint rules that enforce it, and an AI agent harness that teaches coding agents to follow it.

[![Flutter](https://img.shields.io/badge/Flutter-3.47.8%2B-02569B?logo=flutter)](https://flutter.dev)
[![Mason](https://img.shields.io/badge/Mason-bricks-blue)](https://pub.dev/packages/mason_cli)
[![Lints](https://img.shields.io/badge/architecture-analyzer_enforced-green)](docs/packages/redux_rxdart_lints.md)

---

## Quick start

```bash
# 1. Install the bricks (once per machine)
#    fork-url: the fork until upstream (TheJenilDGohel) merges the 1.6+ work.
mason add -g project --git-url https://github.com/jenilseawind-glitch/Flutter-RxDart-Base.git --git-path bricks/project
mason add -g bloc    --git-url https://github.com/jenilseawind-glitch/Flutter-RxDart-Base.git --git-path bricks/bloc
mason add -g harness --git-url https://github.com/jenilseawind-glitch/Flutter-RxDart-Base.git --git-path bricks/harness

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
| [`project`](docs/bricks/project.md) | `2.1.1` | `mason make project`, once | Redux session store, Dio client with 4 interceptors, typed errors, go_router, design tokens and window size classes, UI kit, l10n (en, hi), showcase screen |
| [`bloc`](docs/bricks/bloc.md) | `1.3.0` | `mason make bloc`, once per screen | BLoC, repo, model, page, content widget and 7 passing BLoC tests |
| [`harness`](docs/bricks/harness.md) | `2.7.1` | installed by `project` | `AGENTS.md`, Token Shield, Cursor rules, Claude Code mods, contract ingestion, storage recipes, quality gates, lessons loop |
| [`redux_rxdart_lints`](docs/packages/redux_rxdart_lints.md) | `0.6.1` | wired in by `project` | Turns eight golden rules into analyzer diagnostics |
| [`adaptive_units`](docs/packages/adaptive_units.md) | `0.1.0` | dependency of `project` | Phone-design sizes (`.w`, `.h`, `.r`, `.sp`) that scale on phones and stay 1:1 on tablets; drop-in for `flutter_screenutil` |
| [`snap_logger`](docs/packages/snap_logger.md) | `1.0.0` | dependency of `project` | Snappy console logs, Dio network interceptor with cURL, safe Android printing |

---

## The architecture in one minute (The Omakase Menu)

Instead of debating state libraries per feature, this repository serves a fixed, opinionated **Omakase** menu:

- **Redux holds only the session**: auth token, user data, locale, theme mode. It's persisted to disk and survives cold restarts. Nothing else goes there.
- **Domain Services hold cross-screen reactive state**: live badge counts (e.g. unread bell count), multi-step wizard progress, and real-time feeds live in `lib/services/` exposing a `StreamController.broadcast()`.
- **Each screen has one RxDart BLoC**: for everything it shows: fetching, forms, search, paging. The page creates it and disposes it.
- **Dio does the networking**: behind `ApiBaseHelper`, through a fixed 4-step chain: auth → platform → retry → error mapping. Every failure is a sealed `ApiException` (13 subtypes), and screens bind via `AppResponseBuilder<T>` (automatic loading, error banner with retry).
- **Navigation is declarative and deep-linkable**: `go_router`, centralized in `lib/utils/router/app_router.dart` (one `GoRoute` per path constant in `routes.dart`, plus `AppRouter.navigatorKey` for navigation from outside the widget tree).

```
Page ──stream──▶ BLoC ──await──▶ Repo ──▶ ApiBaseHelper ──▶ Dio + 4 interceptors
                 parses JSON     returns the raw Map
Page ──stream──▶ Domain Services (broadcast streams for cross-screen counters & live feeds)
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

The architecture lints (in the IDE and in `verify.dart`) reject parsing in repos, `setState` in feature widgets, RxDart in widgets, and ScreenUtil sizes in private widgets. All 15 golden rules are in the generated `AGENTS.md`, and the design is explained in [Architecture](docs/architecture.md).

---

## The Opinionated AI Agent Setup (Harness v2.5.0)

This repository couples architecture with a battle-tested **AI Agent Harness** engineered specifically for frontier coding agents (Claude Code, Cursor, Codex, Gemini CLI). It transforms chaotic LLM edits into a deterministic, token-efficient assembly line:

### 1. 🛡️ Token Shield & Context Slicing
- **1-Hour Prompt Caching**: Configured `promptCacheTtl: "1h"` and `subagentPromptCacheTtl: "1h"` in `.claude/settings.json` to leverage Anthropic prompt caching across deep conversations.
- **Context-Slicing Path Rules (`.claude/rules/`)**: Architecture standards (`bloc.md`, `ui.md`, `endpoints.md`, `testing.md`) cost **0 baseline tokens**. They are injected dynamically by Claude Code and Cursor only when matching paths are edited.
- **Output Clamping & Deny Boundaries**: Terminal outputs clamped to 4,000 chars (`bashOutputMaxChars: 4000`) preventing token-draining build logs. Deny rules strictly guard keystores, provisioning profiles, `.dart_tool/`, and generated files (`*.g.dart`, `*.freezed.dart`).

### 2. 🐝 Specialist Agent Swarm & Coordination
Instead of one generalist agent running out of context, tasks multiplex across lean specialist agents (`.claude/agents/`) configured with `omitClaudeMd: true`:
- `@bloc-specialist`: RxDart stream lifecycles, composite subscriptions, emit guards, and concurrency recipes.
- `@ui-artisan`: ScreenUtil public widgets, ResColors tokens, `AppResponseBuilder`, l10n, and zero `setState`.
- `@device-qa`: Declarative end-to-end device testing via Maestro CLI and MCP.
- `@flutter-qa`: One-shot architectural conformance, layer boundary enforcement, and lint audits.
- `@skeptic`: Adversarial plan reviewer attacking reactive state and stream edge cases before coding begins.
- `@docs-scout`: Token-efficient library and documentation researcher (<200 words) shielding the main context.
- **One session by default**: parallel sessions multiply token use, so the harness ships no multi-session tooling. When the owner explicitly wants parallel work, run one session per `git worktree` (`.worktreeinclude` lists the untracked files to copy) on disjoint files, with no messages between sessions.

### 3. 📱 Declarative Device Automation (Maestro)
Replaces brittle accessibility tree parsing and screenshot OCR with deterministic **Maestro YAML flows** (`.maestro/flows/smoke_launch.yaml`). The agent tests real mobile apps on emulators and devices via `maestro test` with zero prompt token bloat.

### 4. 📚 Production Repository Recipes
Codifies production-grade patterns in `.agents/skills/add-endpoint/repo-recipes.md`:
- Standard CRUD with defensive query filtering (`_sanitizeFilters`).
- Capability mixins (`SoftDeletableRepoMixin`, `ActiveToggleRepoMixin`).
- Multipart file and media uploads (`UploadMediaRepoMixin`).
- Bulk and unpaginated fetches (`all=true` with batching fallback).
- Binary streaming and PDF document downloads.
- Cache-aside repositories with in-memory TTL.

### 5. 🧠 5-Tier Memory & Learning Model
Eliminates ceremonial task close-out blockers in favor of a layered memory architecture:
1. **Tier 1 (Ambient)**: Claude Code Auto-Memory (`MEMORY.md` + Auto-Dream) for ambient personal learning across sessions.
2. **Tier 2 (Path-Scoped Rules)**: Layer and API facts in `.claude/rules/*.md`, loaded only when matching files are touched.
3. **Tier 3 (Lint or Test)**: Anything checkable becomes a lint or a test, not prose.
4. **Tier 4 (Permanent Team Rules)**: Repository-wide non-negotiables in `AGENTS.md` §7.
5. **Tier 5 (Offline CLI)**: `scripts/agent/learn.dart` runs one loop: lesson, seen twice, rule line or lint, delete the lesson.

### 6. 🔌 Pre-Bundled Claude Code Plugins & Interactive Commands
Ships five native Anthropic Claude Code mods in `.claude/plugins/`:
- **`golden-guard`**: Stop-time verification gate (`classic.Stop`) enforcing Golden Rules before turn completion, plus the on-demand `/audit` command.
- **`session-flow`**: Real-time terminal status line (`$.ui.status`): branch, dirty files, unpushed commits, worktrees.
- **`output-compactor`**: Intercepts command failure traces, stripping framework boilerplate while preserving error banners.
- **`read-guard`**: Refuses Reads of generated Dart, build output and oversized files without `offset`/`limit`.
- **`shot-shrink`**: Screenshot Reads over 1000px use an 800px copy.

Try: *"Add a profile screen for `GET /me`; the Postman collection is in `docs/`."* More in [the harness docs](docs/bricks/harness.md).

---

## Upgrading the harness in an app

```bash
dart scripts/agent/upgrade.dart
```

It renders the latest release, updates only harness files, and keeps your memory, lessons, own scripts and project rules. On 1.7.0 or older, install the new `upgrade.dart` first; see [Upgrading from 1.7.0 or older](docs/bricks/harness.md#upgrading-from-170-or-older).

---

## Documentation

- [Architecture](docs/architecture.md): layers, the state rule, networking, trade-offs
- Bricks: [`project`](docs/bricks/project.md) · [`bloc`](docs/bricks/bloc.md) · [`harness`](docs/bricks/harness.md) · lints: [`redux_rxdart_lints`](docs/packages/redux_rxdart_lints.md)
- [AI harness research](docs/ai-harness-rnd.md): why the harness works the way it does
- [Roadmap](docs/roadmap.md) · [Contributing](docs/contributing.md)

## Contributing

Every template change bumps its brick's version and CHANGELOG, and CI generates a real app to test it: see [Contributing](docs/contributing.md). AI agents working on this repository should use the `base-maintainer` skill in `.agents/skills/base-maintainer/`.

Released under the [MIT License](LICENSE).
