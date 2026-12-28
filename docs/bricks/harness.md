---
seo_title: "AI coding agent harness for Flutter"
description: "Install the Mason harness, inspect its agent skills and architecture rules, use verification tooling and upgrade the harness in an existing Flutter app."
---

# `harness` Brick

Makes AI coding agents (Claude Code, Codex, Cursor, Copilot, Gemini CLI, ...) build your app the way this architecture expects without token bloat or meta-framework ceremony. Installed by `project` when `include_harness` is on (the default), or on its own:

```bash
mason make harness --project_name my_app \
  --android_package_name com.acme.my_app --ios_bundle_id com.acme.my-app \
  --ai_tool all   # all | universal | claude | cursor
```

Use `--ai_tool universal` to keep only `AGENTS.md`, `.agents/skills/`, `specs/`, and the scripts in `scripts/agent/` with zero editor dotfiles. The tiny `hooks/post_gen.dart` prunes unused tool directories and prints Day-1 next steps; it does not edit `pubspec.yaml`. `project` adds the `redux_rxdart_lints` analyzer plugin in `analysis_options.yaml`; on an existing project, add it yourself (see [`redux_rxdart_lints`](../packages/redux_rxdart_lints.md)).

---

Version 3.4.5 adds a semantic action-boundary acceptance contract in the UI and testing skills. Run the generated `test/semantics_regression_test.dart` when present alongside the verifier; widget tests are not device-level accessibility certification.

## What your app gets

| Path | What it does |
|---|---|
| `AGENTS.md` | The lean contract every agent reads: architecture, 16 golden rules (🔒 = enforced by lints), skill index, tooling, and `specs/` workflow. |
| `CLAUDE.md` | Claude Code's entry: imports `AGENTS.md` and adds the app IDs. |
| `.claude/settings.json` | Zero-token permissions protecting `.env`, `*.g.dart`, `*.freezed.dart`, `build/`, and pre-allowing safe test/verify commands. |
| `.agents/skills/` | Seven portable `agentskills.io` skills (table below). Claude Code reads the entry points in `.claude/skills/`. |
| `.claude/rules/` | Path-scoped rules loaded on-demand: `bloc.md`, `ui.md`, `endpoints.md`, `testing.md`. |
| `.cursor/rules/` | Cursor path-scoped rules with glob frontmatter: `bloc.mdc`, `ui.mdc`, `endpoints.mdc`, `testing.mdc`. |
| `specs/README.md` | Lightweight Git-tracked task spec template (`specs/<feature>.md`) for pending acceptance criteria. |
| `scripts/agent/verify.dart` | The quality gate: `.env` safety → ARB l10n parity → non-mutating formatting → direct Dart CLI golden-rule canary and ordinary diagnostics → Flutter analyzer → tests → Git worktree check. Reports PASS/SKIP/FAIL per step, a `VERIFY_EVIDENCE_JSON` result, and `PARTIAL` if a check is skipped (including `--fast`). `--coverage` includes test coverage. |
| `scripts/agent/intent.dart` | Optional intent gate: verify approved Git scope and execute approved acceptance tests. See the generated specs README for the reviewer-pinned baseline workflow. |
| `.agents/skills/add-endpoint/scripts/ingest_contract.dart` | Ingests OpenAPI/Postman JSON contracts to generate models with defensive parsing (Rule 12), mock fixtures, and endpoint constants. |
| `.mcp.json`, `.cursor/mcp.json` | Dart MCP server (`dart mcp-server`). |

### Skills & Production Recipes

| Skill | Use it for |
|---|---|
| `add-feature` | A new screen or flow: contract → spec → `mason make bloc` → GoRoute → layers → tests → gate |
| `add-endpoint` | Any API work: transport-only repo, defensive model, BLoC call, tests with real JSON (backed by `repo-recipes.md`) |
| `manage-state` | Where state lives; BLoC recipes (submit, cancellation-safe search, pagination, events, several loads, timers); storage & offline cache recipes; Redux changes |
| `build-ui` | Page/content split, tokens, `adaptive_units`, l10n, shared widgets, dialogs, accessibility |
| `write-tests` | BLoC, model, widget, reducer, regression tests, and Flutter `integration_test/` journeys |
| `fix-bug` | Symptom → layer table, every gate step and lint rule |
| `flutter-senior-dev` | Planning, architecture decisions, review |

Codex, Gemini CLI and OpenCode read `.agents/skills/`. Claude Code reads `.claude/skills/`. Cursor reads both. Production repository recipes (CRUD filters, capability mixins, multipart upload, unpaginated fetch, binary streaming, cache-aside) are detailed in `.agents/skills/add-endpoint/repo-recipes.md`.

### Flutter-Native Integration Testing (`integration_test/`)

End-to-end user journeys use Flutter's built-in `integration_test` package instead of external device-test binaries:
- Flows live in `integration_test/` and run with `flutter test integration_test/`.
- Guided by `.agents/skills/write-tests/SKILL.md`.

## Upgrade guidance

The current harness ships `verify.dart`, `intent.dart`, and skill files. To upgrade an existing app, compare the generated harness files in a throwaway app with the project's files, preserving your project rules and settings.

### Upgrading from 1.7.0 or older

The historical upgrade script and learning loop are not shipped in the current source tree. Do not assume a previous app can upgrade automatically; follow [compatibility and upgrades](../compatibility.md) and review the diff before replacing files.

---

See [`CHANGELOG.md`](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/harness/CHANGELOG.md) for version history.
