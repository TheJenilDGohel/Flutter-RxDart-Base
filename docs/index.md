---
seo_title: "Flutter RxDart Base | Flutter architecture starter"
description: "Generate an independent REST or GraphQL Flutter app with Redux session, RxDart BLoCs, Mason scaffolding and analyzer guardrails."
---

<div class="rx-hero" markdown="1">
<div class="rx-eyebrow">Framework · architecture starter · open source</div>

# Flutter RxDart Base

**One way to build a Flutter feature, from state to network to tests.**

Choose an independent REST or GraphQL base. Both generate a Flutter app with Redux session state, RxDart screen BLoCs, Mason scaffolding, responsive UI and analyzer guardrails. Start with the matching showcase and networking contract.

<div class="rx-status" aria-label="Repository versions"><span>Project 2.3.2</span><span>BLoC 1.3.2</span><span>Harness 3.4.2</span><span>Flutter ≥ 3.47.8</span></div>

[Get started](getting-started.md){ .md-button .md-button--primary }
[Explore architecture](architecture.md){ .md-button }
</div>

## Quick start: two independent bases { #quick-start }

### REST base

Use Flutter **3.47.8 or newer** (Dart 3.13.7 minimum). The repository pins Flutter 3.50.0 in FVM and tests both versions in CI. Start in a new app, not an existing production app.

```bash
dart pub global activate mason_cli
mason add -g project --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/project
mason add -g bloc --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/bloc
mason add -g harness --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/harness
flutter create my_app
cd my_app
mason make project
flutter run
```

The showcase screen is your first checkpoint. Follow the [complete getting started guide](getting-started.md) to scaffold a feature, add its route and verify it.

### GraphQL base

Use the independent [GraphQL Base brick](bricks/graphql.md) (0.1.0) for a complete GraphQL-first Flutter project instead of the REST generator. Begin in an empty directory with `mason make graphql`; no existing project or extra brick is required.

<div class="rx-cards" markdown="1">
<div class="rx-card" markdown="1">
**First feature**

Build, wire and test a generated profile screen. [Walk through a real scaffold →](guides/first-feature.md)
</div>
<div class="rx-card" markdown="1">
**Choose the right state**

Understand Redux vs BLoC vs a shared stream. [State ownership →](guides/state.md)
</div>
<div class="rx-card" markdown="1">
**Networking without surprises**

Follow the actual Dio chain, cancellation and typed errors. [Networking guide →](guides/networking.md)
</div>
<div class="rx-card" markdown="1">
**Debug and ship**

Find fixes for generator, analyzer and test failures. [Troubleshooting →](guides/troubleshooting.md)
</div>
</div>

## What's in the box

Versions below are the current repository manifests, not a promise that every package has a pub.dev release.

| Component | Version | Purpose |
| --- | --- | --- |
| [Project brick](bricks/project.md) | 2.3.2 | App setup, Redux, Dio, routing, localization, UI kit and showcase |
| [GraphQL Base brick](bricks/graphql.md) | 0.1.0 | Independent complete Flutter project with typed GraphQL auth, queries and mutations |
| [BLoC brick](bricks/bloc.md) | 1.3.2 | Feature folders, BLoC, repository, model, page and 10 test cases |
| [Harness brick](bricks/harness.md) | 3.4.2 | Agent contract, skills, specs, MCP config and verification gate |
| [Snap Logger](packages/snap_logger.md) | 0.0.3 | Structured logs and Dio inspection; [pub.dev](https://pub.dev/packages/snap_logger) |
| [Adaptive Units](packages/adaptive_units.md) | 0.0.1-beta.1 | Responsive sizing, adaptive panes and layout |
| [Redux RxDart Lints](packages/redux_rxdart_lints.md) | 0.7.0 | Nine analyzer rules; Git/path plugin, not a pub.dev release in this checkout |

## REST architecture in one minute { #the-architecture-in-one-minute }

<div class="rx-flow" aria-label="Widget renders BLoC stream; BLoC calls a repository; repository calls ApiBaseHelper; Dio performs HTTP">
  <span>Widget</span><b>→</b><span>RxDart BLoC</span><b>→</b><span>Repo</span><b>→</b><span>ApiBaseHelper</span><b>→</b><span>Dio</span>
</div>

- **Redux:** only the persisted token, user data and locale.
- **Domain service:** a shared in-memory stream when multiple screens need the same reactive value.
- **BLoC:** a screen's transient fetching, form, paging and search state.
- **Repository:** transport only; returns a raw map. BLoC parses the model and exposes a stream that widgets render through `AppResponseBuilder`.

[Architecture reference](architecture.md) · [State ownership guide](guides/state.md) · [Network contract](guides/networking.md)

## AI agent harness { #the-opinionated-ai-agent-setup-harness-v310 }

The optional harness is a set of files generated into your app, not a separate subscription or hosted agent.

### 1. Progressive-disclosure skills & path-scoped rules { #1-progressive-disclosure-skills-path-scoped-rules }

Seven task skills in `.agents/skills/`, editor entry points and path-specific rules teach the architecture. Only the relevant skill needs loading.

### 2. Flutter-native testing { #2-flutter-native-testing-test-integration_test }

Use `flutter test` for unit, BLoC and widget tests; author integration journeys in `integration_test/`. The generated `verify.dart` runs the local quality gate.

### 3. Production repository recipes { #3-production-repository-recipes }

The harness includes recipes for API contracts, CRUD, pagination, uploads, cancellation and opt-in network behavior. [Recipes and testing](guides/recipes.md) points to their actual source.

### 4. Git-tracked task specs { #4-git-tracked-task-specs-specs }

Define acceptance criteria in `specs/<feature>.md`, scaffold with Mason, wire the route, and verify. [Harness reference](bricks/harness.md) explains the generated paths.

## Upgrading the harness in an app

Current harness 3.4.2 ships `scripts/agent/verify.dart` and `scripts/agent/intent.dart`, not the older automatic `upgrade.dart` or `wire_route.dart` utilities. Compare generated changes in a new Git branch and merge selectively. See [Compatibility & upgrades](compatibility.md).

## Documentation

Browse the tabs above, or use the [getting started guide](getting-started.md), [architecture reference](architecture.md), [package docs](packages/snap_logger.md) and [troubleshooting](guides/troubleshooting.md).

## Contributing

Read [maintainer rules](contributing.md). Repository changes are tested through CI; app-specific changes belong in the app generated from the base.

[MIT License](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/LICENSE)
