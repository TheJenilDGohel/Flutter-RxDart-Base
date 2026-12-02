# Antigravity & AI Agent Instructions — Flutter-RxDart-Base Workspace

This repository is the Mason Workspace source repository providing templates, bricks, tooling, and the custom linter for the **Flutter RxDart Base Architecture**.

## 🧭 Repository Layout

```
.
├── bricks/
│   ├── project/                  # Scaffolds initial Flutter app architecture (v2.1.0)
│   ├── bloc/                     # Scaffolds feature modules with BLoC and tests (v1.3.0)
│   └── harness/                  # Scaffolds AI Agent Harness onto apps (v2.7.0)
├── packages/
│   ├── redux_rxdart_lints/       # Custom lint package enforcing golden rules (v0.6.0)
│   └── adaptive_units/           # ScreenUtil-compatible sizes: scale below 600dp, 1:1 above (v0.1.0)
├── tool/
│   ├── smoke.dart                # E2E: create -> project -> bloc -> strict format -> recipes -> analyze -> test -> lint
│   ├── harness_recipes.dart      # Pastes the harness BLoC recipes (verbatim) into the smoke app; fixture in recipe_fixture/
│   ├── docs_check.dart           # Validates markdown links
│   ├── harness_check.dart        # Harness docs may only reference generated paths/types/lint rules
│   ├── test_harness_upgrade.dart # E2E test of the harness's scripts/agent/upgrade.dart
│   ├── test_harness_learn.dart   # E2E test of the harness's scripts/agent/learn.dart (lessons loop)
│   ├── test_harness_budget.dart  # E2E test of the harness's scripts/agent/budget.dart
│   ├── eval.dart                 # Harness compliance gates (budget, mods wired, root marketplace = brick mods)
│   ├── adversarial_test.dart     # Generated app: hostile edits caught, wire_route, full verify.dart
│   └── version_gate.dart         # Version bump + CHANGELOG entry required for shipped changes
├── .claude-plugin/               # Marketplace serving the harness brick's Claude Code mods (no copies)
├── docs/                         # Extended architectural guides, brick references, and roadmap
└── .github/workflows/            # ci.yml, version-gate.yml, docs.yml, dependency-audit.yml, dependency-gate.yml, changelog.yml
```

## ⚡ Maintainer Verification Quality Gates

Run these commands before committing any changes:

1. **Docs Link Integrity**:
   ```bash
   dart run tool/docs_check.dart
   ```
2. **Full E2E Generation Smoke Test** (`--build apk` / `--build ios` also builds the app; CI does both):
   ```bash
   dart run tool/smoke.dart
   ```
3. **Linter Package Analysis + Rule Fixtures**:
   ```bash
   dart analyze --fatal-infos packages/redux_rxdart_lints
   (cd packages/redux_rxdart_lints && dart run tool/check_fixture.dart)
   ```
4. **Workspace Formatting & Code Analysis** (brick templates are excluded; they are checked through the smoke test):
   ```bash
   dart format --set-exit-if-changed tool bricks/project/hooks bricks/bloc/hooks bricks/harness/__brick__/scripts/agent
   dart analyze --fatal-infos tool bricks/project/hooks bricks/bloc/hooks bricks/harness/__brick__/scripts/agent
   ```
5. **Harness Checks**:
   ```bash
   dart run tool/harness_check.dart
   dart run tool/eval.dart
   dart run tool/test_harness_upgrade.dart
   dart run tool/test_harness_learn.dart
   dart run tool/test_harness_budget.dart
   dart run tool/adversarial_test.dart
   dart run tool/version_gate.dart origin/main
   ```
6. **Claude Code mods** (CI job `claude-mods` runs the same). For each mod under `bricks/harness/__brick__/.claude/plugins/`: `claude plugin test` and `claude plugin validate --strict .` inside it; `claude plugin validate --strict .` at the root and in `bricks/harness/__brick__/.claude/plugins` for the two marketplaces.

## 🔒 Maintainer Rules

1. **Brick Versioning & CHANGELOG**: Every template or hook change to a brick requires bumping `version` in its `brick.yaml` and documenting changes in that brick's `CHANGELOG.md`.
2. **Documentation Currency**: Keep `README.md`, `docs/`, and brick documentation synchronized with template changes.
3. **Golden Rules Consistency**: Enforceable Golden Rules in `bricks/harness/__brick__/AGENTS.md` must be mirrored in `packages/redux_rxdart_lints`, with an `expect_lint` case in its `example/` fixture.
4. **Canonical Repo URLs**: Upstream is `TheJenilDGohel/Flutter-RxDart-Base`. All URLs across bricks, packages, scripts, and docs must always point to `TheJenilDGohel/Flutter-RxDart-Base` (never fork URLs). See [`docs/contributing.md` §6](docs/contributing.md#6-urls-point-at-one-canonical-org).
5. **Git Commit Policy**: Conventional Commits format (`feat(...)`, `fix(...)`, `docs(...)`). Never commit without explicit instruction.
6. **Harness Skills**: the eight skills in `bricks/harness/__brick__/.agents/skills/` must describe only real generated code (`tool/harness_check.dart`), keep their `.claude/skills/` entry points identical in name and description, and be listed in `.harness/version.json` → `managed_skills`. Recipe code is compiled in a generated app before release.
7. **Isolated Agent Branch & Worktree Workflow (Mandatory)**:
   - **Never work directly on `main`.** Every maintainer agent must create its own isolated branch (`agent/<agent>/<task-slug>`, e.g. `agent/antigravity/fix-adaptive-pane`) or `git worktree` (`git worktree add ../wt-<slug> -b agent/<agent>/<task-slug>`) from `main` before editing any file.
   - **OSS Agentic Loop**:
     1. *Isolate*: Sync `main`, branch/worktree per task.
     2. *Map*: Follow `base-maintainer` §1 to identify every coupled file (version, CHANGELOG, mirrored docs, lints, skills).
     3. *Implement*: Keep changes atomic and scoped to one brick/package/feature.
     4. *Verify*: Run all applicable gates (`docs_check`, `harness_check`, `eval`, `version_gate`, package tests/analyze, `smoke`).
     5. *Review & Handoff*: Leave a clean diff on the agent branch; never merge to `main` or push without explicit user instruction.

## 🧰 Skill for Maintainers

For any change to this workspace, use the `base-maintainer` skill (`.agents/skills/base-maintainer/SKILL.md`; Claude Code: `.claude/skills/base-maintainer/`). It maps each kind of change to the files and gates it touches, and covers taking in lessons that apps propose upstream (`learn.dart upstream`).

See [`docs/contributing.md`](docs/contributing.md) for complete maintainer details.

## 📌 Pending Package Launch Handoff

Branch `agent/antigravity/fix-readme-images-and-cd` has the following ready to merge to `main` and publish:

1. **`snap_logger` (`0.0.2`)**: `README.md` images updated to `raw.githubusercontent.com` URLs so they render on `pub.dev` (0.0.1 is already live on `pub.dev` under `dev.jenildgohel@gmail.com`). Merge to `main` and publish `0.0.2` (or tag `snap_logger-v0.0.2`).
2. **`adaptive_units` (`0.0.1-beta.1`)**: `README.md` images updated to `raw.githubusercontent.com` URLs and `.pubignore` added; ready for final review and launch next.
3. **`redux_rxdart_lints` (`0.6.3`)**: Before publishing to `pub.dev`, remove `publish_to: 'none'`, update `environment.sdk` from `^3.11.0` to `>=3.13.0 <4.0.0` (required by `analyzer: ^14.7.0`), and align `README.md` / `SKILL.md` notes.
4. **CD Workflow**: [`.github/workflows/publish-packages.yml`](.github/workflows/publish-packages.yml) is configured for pub.dev OIDC publishing on `<pkg>-v*` tags or `workflow_dispatch` — enable GitHub Actions publishing in each package's `pub.dev` Admin settings before tagging.

*(Remove this section once all three packages are launched.)*
