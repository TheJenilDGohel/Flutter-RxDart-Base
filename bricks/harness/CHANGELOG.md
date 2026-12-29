# Changelog

## 3.4.5

- Make semantic action boundaries a UI acceptance contract with focused generated tests, including distinct actions, keyboard traversal, localized loading and disabled state, and negative controls.
- Keep Flutter widget-test evidence distinct from actual device accessibility testing.

## 3.4.4

- Use the direct Dart CLI's machine diagnostics for the live lint probe and real project diagnostics before retaining the Flutter analyzer gate. Fail closed if the probe is missing, another diagnostic exists, or the analyzer crashes; avoid the Flutter/LSP plugin completion race on the minimum SDK. Both supported SDK smoke tests prove ordinary-source lint rejection.

## 3.4.3

- Make verifier evidence explicit with PASS/SKIP/FAIL, a machine-readable outcome, non-mutating format checks, Git worktree safety, and a disposable analyzer lint canary. `--fast` reports skipped tests as a partial result rather than a full pass.

## 3.4.2

- Guard live-search error emissions with the captured request token, so superseded searches cannot overwrite current results. Add a deterministic fixture regression.

## 3.4.1

- Build Flutter test assets by default in the generated verifier so real user actions and shader-dependent widget tests execute with required assets. Keep all quality gates and reporter/coverage options.

## 3.4.0

- Add analyzer-enforced Golden Rule 16: direct feature layer dependency boundaries, with real generated-app bad-import and valid-scope checks.

## 3.3.0

- Add opt-in intent verification: a reviewer-pinned baseline contains scope and acceptance tests; check committed, staged, worktree and untracked paths, reject changed approval files, and execute exact named acceptance tests. Keep the ordinary verification gate unchanged.

## 3.2.0

- **Opt-In AI Tool Selection (`ai_tool`)**: Added `ai_tool` enum var (`all` [default], `universal`, `claude`, `cursor`) and a tiny `hooks/post_gen.dart` that prunes unused editor dotfiles while keeping `AGENTS.md`, `.agents/skills/`, `specs/`, and `verify.dart` as the single source of truth, plus prints Day-1 next steps.
- **Zero-Token Claude Guardrails**: Added minimal `.claude/settings.json` with `permissions.deny` (`.env`, `.env.*`, `*.g.dart`, `*.freezed.dart`, `build/**`, `.dart_tool/**`) and safe `permissions.allow` dev commands (no blocking hooks).
- **Stronger `scripts/agent/verify.dart`**: Added `.env` git-tracking secret guard, `app_en.arb`/`app_hi.arb` localization parity check, opt-in `--coverage` line-coverage summary, and cleaner failing test summary lines.
- **Stale API & Metadata Cleanup**: Replaced deprecated `ScreenUtilInit` with `AdaptiveUnitsApp` in `write-tests` and `architecture.md`, replaced `ScreenUtil` in `build-ui` description with `adaptive_units`, pointed flaky-test notes at `AGENTS.md §6`, and updated `brick.yaml` description.

## 3.1.0

- **Zero-Bloat Omakase**: Removed `.harness/` (`active-context.md`, `progress.md`, `lessons.md`, `guard-rules.json`, `version.json`), `evolve-harness` skill, and 10 meta-scripts (`upgrade.dart`, `learn.dart`, `budget.dart`, `snapshot.dart`, `watch.dart`, `on_edit.dart`, `affected_tests.dart`, `wire_route.dart`, `verify.sh`, `verify.ps1`).
- **Git Specs (`specs/`)**: Added `specs/README.md` for lightweight, Git-tracked task contracts instead of markdown memory files.
- **Skill-scoped `ingest_contract.dart`**: Moved `ingest_contract.dart` into `.agents/skills/add-endpoint/scripts/ingest_contract.dart`.
- **Lean `verify.dart`**: Simplified `scripts/agent/verify.dart` to `format` → `flutter analyze --fatal-infos` → `flutter test`.

## 3.0.0

- **Skills-first unbloat**: Removed `.claude/agents/` (6 subagents), `.claude/plugins/` (5 TypeScript hook mods), `.claude/settings.json`, and `.worktreeinclude` to eliminate subagent re-teaching tax and token bloat.
- **Removed Maestro**: Removed `.maestro/`, `maestro` MCP server from `.mcp.json` and `.cursor/mcp.json`, and `device-qa`.
- **Flutter `integration_test` skill**: Updated `write-tests` to guide Flutter's native `integration_test/` flows instead of Maestro.
- **Upgrade safety**: Added retired subagent/Maestro/`.worktreeinclude` paths to `_retiredFiles` in `scripts/agent/upgrade.dart` and fixed `upstream_repo` in `.harness/version.json` to `TheJenilDGohel/Flutter-RxDart-Base.git`.

## 2.7.2

- `upgrade.dart` points at the canonical upstream repository (`TheJenilDGohel/Flutter-RxDart-Base`).

## 2.7.1

- Updated `scripts/agent/verify.dart` FVM guidance to recommend `fvm use 3.50.0` for latest Flutter 3.50.0 / Dart 3.14.0 SDKs.

## 2.7.0

- **Sizes come from `adaptive_units`** (project 2.1.0): `build-ui`, `flutter-senior-dev` (`architecture.md`, `base-gaps.md`, `ui-conventions.md`), `fix-bug` and `.claude/rules/ui.md` (+ Cursor) name it; `build-ui` names the `material_ui` import (older apps: `flutter/material.dart`).
- **Rule 13 is about `flutter_screenutil` only**: it skips private widgets on resize, `adaptive_units` rebuilds them. `AGENTS.md`, the rules and `fix-bug` say so; the lint already resolved units to `flutter_screenutil`, and `golden-guard` 0.3.0's regex R13 now also only checks files that import it.

## 2.6.2

- The mods' marketplace (`.claude/plugins/.claude-plugin/marketplace.json`) has a `description`, so `claude plugin validate --strict` passes for the marketplace, not only for each mod.
- Repository (not shipped): the root `.claude-plugin/marketplace.json` served stale copies of three mods (`golden-guard` 0.1.0 still read `process.platform` and carried another app's rules) and missed `read-guard` and `shot-shrink`. It now points at the brick's folders, the copies are deleted, and `tool/eval.dart` fails if the two marketplaces list different mods or the root one serves anything but the brick. CI now runs `tool/eval.dart` and `tool/adversarial_test.dart` and formats and analyzes the harness scripts.

## 2.6.1

Found upgrading a real app (Windows, native-asset dependencies) from 2.4.1.

- **Agent scripts run as `dart scripts/agent/<x>.dart`, not `dart run`**: `dart run` resolves the app's packages and runs their build hooks first, so in an app with a native-asset dependency (`pdfium_dart`, `sqlite3`, ...) and no C compiler every harness command failed with "Running build hooks failed" before the script started, and so did `verify.dart`'s budget, lessons and snapshot steps. The scripts import only `dart:` libraries, so the plain VM form skips pub resolution and hooks (and works before `pub get`). Docs, skills, agents, `.claude/settings.json` permissions, `verify.dart` steps and the repo's tests use it. Existing apps keep their `settings.json`: `upgrade.dart` prints the new permission lines to add.
- `budget.dart` no longer counts `\r`: a CRLF checkout on Windows was reported about one character per line over.
- `.harness/.gitignore` also ignores the upgrade's `.backup_*/` and `.staging_upgrade/` (an app had committed the staging folder). `upgrade.dart` appends ignore lines the template has and an existing `.harness/.gitignore` lacks, keeping the project's own.
- `AGENTS.md` §6 and `evolve-harness` name `.harness/guard-rules.json` (2.6.0) as a promotion target for project conventions a regex can catch.

## 2.6.0

- **Token budget by default** (from a project that burned its weekly limit on a PM + builder + helper setup):
  - `.claude/settings.json`: `model: sonnet`, `crossSessionInbound: hold` (an idle session no longer wakes and re-sends its whole context for each peer message), `subagentPromptCacheTtl: 5m` (short subagents don't pay 1h cache writes), and `teammateMode` removed (agent teams stay off).
  - New `scripts/agent/affected_tests.dart`: runs only the tests mirroring the changed `lib/` files, prints failures only, and detects failures from output because `fvm` on Windows can exit 0 on a failed run. Full `verify.dart` moves to shared-code commits and milestones.
  - `CLAUDE.md` template cut to the essentials: one session, tests per change, Maestro at milestones, short always-loaded files.
  - `AGENTS.md` §4: one session by default; parallel work only on request, one `git worktree` per session; device testing runs Maestro flows as commands, never screenshot-driven passes.
  - **Removed** `scripts/team/` (`task_handoff`, `heartbeat`, `worktree`) and `.harness/team-protocol.md`; `upgrade.dart` deletes them from existing projects. Adversarial check 5 (team mailbox) removed with them.
- **Harness diet** (always-loaded context is paid on every turn):
  - New `scripts/agent/budget.dart`, run as a `verify.dart` step and in CI: fails when the always-loaded files pass 12k chars or a path-scoped rules file passes 2k, naming the file and the overshoot.
  - `learn.dart`: one loop (lesson, seen twice, rule line or lint, delete the lesson); `promote` deletes the lesson, `prune` deletes lessons seen once and not in 90 days, `lessons.md` is capped at 30 active lessons.
  - `evolve-harness` skill rewritten around that loop; `authoring-skills.md` folded in and removed by `upgrade.dart`. `AGENTS.md` golden rules trimmed to one example pair each.
  - `memory` MCP server removed from `.mcp.json` (Auto-Memory and `.claude/rules/` cover it without loading a tool schema every session).
  - `session-flow` 0.2.0: `/handoff` and `/pickup` removed (each injected a prompt over 400 chars and duplicated `active-context.md`); the git status line stays.
  - New mods `read-guard` (refuses Reads of `*.g.dart`, `*.freezed.dart`, `build/`, `.dart_tool/` and files over 30k chars without `offset`/`limit`) and `shot-shrink` (screenshot Reads over 1000px use an 800px copy). Both are enabled in `.claude/settings.json`.
  - Fixed `marketplace.json` plugin sources: they are relative to `.claude/plugins`, so `./golden-guard`, not `./plugins/golden-guard` (the mods never loaded before).
  - `golden-guard` R13 no longer flags the `State` class of a public widget.
  - `tool/eval.dart` section 7: the brick passes `budget.dart`, and every marketplace mod resolves to a plugin with hooks and is enabled.
- **Contract matches the code** (architecture review):
  - `AGENTS.md` rule 11, `fix-bug` and `.claude/rules/endpoints.md` (+ Cursor) said a 401 triggers a silent refresh; the base logs out on any 401 while signed in. They now say so, with silent refresh as opt-in recipe H.
  - Lints that silently do not run: a git-sourced analyzer plugin needs Dart 3.13 / Flutter 3.47, and older SDKs skip it without an error. `verify.dart` now prints a warning up front (pin a newer SDK with FVM, or upgrade) and ends with "passed WITHOUT the golden-rule lints"; `AGENTS.md` says the 🔒 rules then need a manual check.
  - Path-scoped rules that never loaded: `ui.md` matched `views/` but not `*_page.dart`, `endpoints.md` matched `models/` but the bloc brick writes `model/`, `bloc.md` matched `*_event.dart` / `*_state.dart` that this architecture never creates. Globs fixed in `.claude/rules/` and `.cursor/rules/`; `tool/harness_check.dart` now fails when a glob matches no generated file or the Claude and Cursor globs differ.
  - `AGENTS.md` no longer calls `on_edit.dart` "the edit hook" (nothing runs it as one) and points at the warm `mcp__dart` analyze first; `on_edit.dart` no longer claims "<1.5s".
  - `affected_tests.dart` treats everything in `lib/` outside `lib/features/` as shared code (a fixed list named `lib/core/` and `lib/config/`, which the bricks never generate, and missed `lib/redux/` and any folder an app adds).
- **Mods**:
  - `golden-guard` 0.2.0: dropped rules from another app (`lib/storage/`, `AuthSession.signOut`, `AppDateFormat`, `gu` ARB, `Future.delayed`, BLoC text and file-name literals) that blocked Stop on base code; R4 uses the same allow-list as `no_rxdart_in_ui`; new R14 `withOpacity`; the Stop gate keeps warning-level golden lints from the analyzer (`no_fetch_without_token`, `no_unclosed_subject`, `no_with_opacity` were dropped with every non-error); `fvm` only when the project uses it; `/audit` diffs against origin's default branch instead of `main`. It also no longer reads `process.platform`, which is undefined in a hooks module, so the analyzer step used to fail silently and return nothing.
  - `golden-guard` project rules: regex rules in `.harness/guard-rules.json` (`pattern`, `message`, optional `paths` / `exclude`) are reported as `P <message>` at Stop and in `/audit`, and its `audit` text extends the `/audit` review. The file ships empty and `upgrade.dart` adds it when missing and never overwrites it, so an app keeps its conventions across upgrades instead of patching the shipped mod.
  - `output-compactor` 0.2.0: compacted `dart analyze` output keeps warnings and infos (errors first) instead of errors only, since `--fatal-infos` fails on them.
  - `shot-shrink` works on macOS (`sips`) and Linux (ImageMagick), not only Windows, and writes a `*` `.gitignore` into each `.small/` folder.
  - Every mod manifest has an `author`, so `claude plugin validate --strict` passes.
- **Navigation**: `wire_route.dart` wires go_router (project 2.0.0) by adding a `GoRoute` above `// wire_route:routes`, and still wires `onGenerateRoute` routers; it refuses only `auto_route`. Skills, `architecture.md` and recipe D use `context.push` / `context.go`, with the `Navigator.pushNamed` form named for older apps.
- **Networking and large screens** (project 2.0.0): skills and references describe the 4-interceptor chain without a connectivity pre-check, `WindowSize` / `AppContentWidth`, and ScreenUtil running 1:1 from 600dp. New repo recipe I: the native HTTP stack (`native_dio_adapter`) as an opt-in, with its measured costs (buffered uploads and progress, pinning and proxy ignored, iOS 15, Play services, Kotlin Gradle Plugin) and the `ClientException` mapping it needs.
- **Rule 12 parsed defensively only against null** (from testing generated models): `(json['id'] as num?)?.toInt() ?? 0` and `(json['items'] as List? ?? [])` throw on a wrong wire type (`"42"`, `{}`), which `write-tests` asks to survive. `AGENTS.md` rule 12, `add-endpoint`, `fix-bug/gate-failures.md`, `.claude/rules/endpoints.md` (+ Cursor) and recipes B/C now use switch expressions that fall back (`switch (json['id']) { final num v => v.toInt(), final String v => num.tryParse(v)?.toInt() ?? 0, _ => 0 }`), clean under `strict-casts`, `strict-raw-types` and `prefer_final_locals`.
- **`ingest_contract.dart`** generated wrong code: nested objects became `String` (`"{id: 7}"`), lists became `List<dynamic>`, `/orders/{id}` became a const with a literal `{id}`, an endpoint without an example got an invented `id`/`name` model, and `--scaffold` with no match silently scaffolded the first endpoint. Now: one model class per nested object, typed lists, `Object?` for fields null in the example, `ApiConstants` entries in the base's style (`static String get x => '$baseUrl/...'`, a function for path params), no model without an example (exit 2), an error listing the endpoints when the name matches none or several (exit 1). Output verified in a generated app under `flutter analyze --fatal-infos` with a parse test of the example and of wrong-typed input.
- **Faster Stop gate**: a CLI `dart analyze` of one file measured ~23 s (8 s analyzer + 15 s lint plugin start). `golden-guard` asks the warm `dart` MCP server's `analyze_files` first (milliseconds once warm; errors in the changed files only) and falls back to the CLI. That server does not run analyzer plugins, so the golden rules stay with the regex scan; `AGENTS.md` and `on_edit.dart` now say the warm `mcp__dart` analyze skips the 🔒 lints.
- **Reading recipes by section**: `AGENTS.md` §4 tells agents to grep `^## ` in `*-recipes.md` and read one section (`bloc-recipes.md` is ~4.5k tokens whole).
- **TLS advisory**: `verify.dart` warns on Dart < 3.13.7 (Flutter < 3.47.8), whose `dart:io` trusts the compromised eMudhra CAs (GHSA-frr6-h895-5pxp), with the FVM fix.
- **Smaller fixes**: the Maestro smoke flow uses the app's package (`appId` was hardcoded to `com.example.app`) and asserts Flutter's error screen is absent; `.cursor/mcp.json` gains `maestro`; new `.harness/.gitignore` (`.loop_guard.json`, `diagnostics.json`, added to existing apps by `upgrade.dart`); the `flutter-qa` reviewer runs on Sonnet.

## 2.5.0

- **API Contract Ingestion Tool (`scripts/agent/ingest_contract.dart`)**:
  - Scaffolds models with defensive JSON parsing per Golden Rule #12 (`(json['id'] as num?)?.toInt() ?? 0`, list maps, date parsing).
  - Automatically extracts and formats mock response fixtures into `test/fixtures/` and outputs `ApiConstants` entries.
  - Supports both OpenAPI / Swagger (v2, v3) and Postman Collection (v2, v2.1) JSON contracts.
- **Silent Token Refresh & Queued Request Replay**:
  - Updated `AGENTS.md` Rule 11 to formally support silent token refresh flows.
  - Added Recipe H to `.agents/skills/add-endpoint/repo-recipes.md` implementing `SessionRefreshHandler` with mutex deduplication and queued replay before dispatching `LogoutAction`.
- **Storage & Offline Cache Architecture**:
  - Added `.agents/skills/manage-state/storage-recipes.md` documenting transparent cache-aside with SQLite / Drift (`LocalCacheMixin`), key-value persistence (`LocalStorage`), and offline mutation queues (`OfflineSyncQueue`).
  - Linked storage recipes into `.agents/skills/manage-state/SKILL.md`.
- **Custom Linter Hardening (`redux_rxdart_lints 0.5.0`)**:
  - Locked Rule 8 with `no_fetch_without_token`: enforces `createNewToken()` in BLoC `fetch()` methods.
  - Added Rule 14 `no_with_opacity`: flags `.withOpacity()` in widget trees, enforcing `Color.withValues(alpha: ...)` or design-system tokens.
  - Added Rule 15 `no_unclosed_subject`: flags unclosed `BehaviorSubject` / `PublishSubject` instances in BLoC `dispose()`.
- **Headless Compliance & Eval Suite (`tool/eval.dart`)**:
  - Expanded benchmark suite to 6 pillars, validating contract ingestion tooling, all 8 lint rules, and anti-ceremony standards.

## 2.4.1

- **Hardened `/pickup` Command (`session-flow`)**:
  - Added optional task argument support (`/pickup [task]`) allowing instant resumption of explicit tasks or flows.
  - Added automatic active WIP discovery from uncommitted files and parsed markdown checklist items (`- [ ]`) from `.harness/active-context.md`.
  - Replaced the brittle 1-line halt with an interactive numbered candidate menu when multiple tasks are pending, eliminating dead-ends.
- **Cross-Platform Resilience (`golden-guard`)**:
  - Removed Windows-only shell assumptions (`cmd /c`) and made `fvm` fallback gracefully to standard `dart analyze`.
  - Upgraded cache key invalidation from raw file names to content hashing, preventing skipped checks on modified files.
  - Added loop protection on `classic.Stop` to prevent unresolvable blocking loops.
- **Failure Header Preservation (`output-compactor`)**:
  - Preserved root-cause error banners and stack bounds on test execution failures, eliminating blank teardown fallbacks.

## 2.4.0

- **Integrated Claude Code Plugins / Mods (`.claude/plugins/`)**: Pre-bundled three Anthropic-standard Claude Code mods into the harness:
  - **`golden-guard`**: Stop-time verification gate (`classic.Stop`) enforcing `AGENTS.md` Golden Rules (R1, R2, R3, R4, R13, and stylistic tokens) alongside `fvm dart analyze`, plus the on-demand `/audit` command.
  - **`session-flow`**: Real-time terminal status line (`$.ui.status`) showing branch, dirty files, unpushed commits, and worktree count, plus deterministic `/pickup` and `/handoff` session bookends.
  - **`output-compactor`**: Token-shielding post-tool hook intercepting `Bash` failures (`maestro test`, `flutter test`, `dart analyze`), compacting verbose terminal stack traces and ASCII art into concise, high-signal summaries.
- **Configured Local Marketplace**: Pre-configured `extraKnownMarketplaces` with `harness-mods` in `.claude/settings.json`, auto-enabling the three plugins across all sessions and worktrees.
- **Upgraded Sync Engine (`upgrade.dart`)**: Added `.claude/plugins` to managed sync paths to preserve user customizations during harness upgrades.

## 2.3.0

- **Cross-IDE Path-Scoped Rules (`.cursor/rules/*.mdc`)**: Added first-class Cursor rule definitions (`bloc.mdc`, `endpoints.mdc`, `ui.mdc`, `testing.mdc`) using glob frontmatter targeting specific folders (`lib/**/bloc/`, `lib/**/repo/`, `lib/**/views/`, `test/`), automatically synchronized during `scripts/agent/upgrade.dart`.
- **Anti-Loop Circuit Breaker (`scripts/agent/on_edit.dart`)**: Added persistent loop tracking in `.harness/.loop_guard.json` that halts runaway retry loops with exit code `2` on the 3rd consecutive identical failure signature, preventing token exhaustion. Added `--reset-guard` command.
- **Intelligent Error Stripping & Framework Stack Trace Pruning (`scripts/agent/on_edit.dart` & `scripts/agent/verify.dart`)**: Filtered out Dart analyzer boilerplates (`Analyzing...`, `issues found`) and trimmed internal Flutter framework stack traces (`package:flutter/src/`, `package:test_api/`, `dart:async/`), delivering ~80% token reduction on test/build failures.
- **Contrastive Golden Rule Snippets (`AGENTS.md`)**: Embedded explicit `// ❌ BAD` vs `// ✅ GOOD` code examples directly under locked Golden Rules 1, 2, 3, 4, and 13 to eliminate hallucinations and ambiguity.
- **Layer-Boundary Compaction Protocol (`add-feature` & `build-ui` skills)**: Added formal context compaction checkpoints between BLoC unit testing and UI implementation, dropping raw JSON schemas, network traces, and test output before generating widgets.
- **Ground-Truth RAG & Anti-Ceremony Grounding**: Overhauled `AGENTS.md` §6 to eliminate mandatory external Knowledge Graph lookups on standard edits, grounded RAG in Dart LSP (`mcp__dart`), and introduced "No close-out tax on small edits" to bypass expensive post-task rituals on iterative fixes.
- **Automated Multi-Agent Swarm & Worktree Lifecycle**: Added `scripts/team/worktree.dart` (1-command worktree provisioning mirroring configuration), `scripts/agent/watch.dart` (background watcher caching `diagnostics.json`), and enhanced `scripts/team/task_handoff.dart` (`send`, `inbox`, `wait-human`, `resume`).
- **Automated Compliance & Eval Suite (`tool/eval.dart`)**: Added comprehensive test harness validating golden rule custom lints, circuit breaker thresholds, stack trace pruning, and cross-IDE rule schemas.

## 2.1.1

- **Subagent Model & Context Optimization**: Changed `@skeptic` subagent from `opus` to `sonnet`, reducing adversarial review token consumption by 80% while retaining deep analysis.
- **Removed `PostToolUse` Hook from Default Settings**: Removed the default per-edit hook in `.claude/settings.json` to prevent FVM SDK kernel mismatch exceptions and per-edit token accumulation in long sessions.

## 2.1.0

- **Adversarial Plan Reviewer Subagent (`.claude/agents/skeptic.md`)**: Introduced `@skeptic`, a read-only specialist designed to attack implementation plans, state models, and reactive designs before coding begins. Evaluates BLoC/stream lifecycles, race conditions, offline handling, and boundaries with a maximum of 5 ranked risks and an explicit actionable verdict.
- **Token-Shielded Documentation Scout (`.claude/agents/docs-scout.md`)**: Introduced `@docs-scout`, a fast, token-efficient research librarian configured with Haiku and `WebFetch` to fetch and digest third-party library, pub package, and API documentation into compact summaries strictly under 200 words, shielding the main agent context from heavy web/README bloat.
- **Automated `PostToolUse` Hook for In-Flight Verification**: Configured a native `PostToolUse` lifecycle hook in `.claude/settings.json` running `dart run scripts/agent/on_edit.dart` automatically after `Edit` and `Write` actions, providing instantaneous formatting and custom lint feedback without requiring manual tool invocations.
- **Enhanced Root-Cause Debugging Protocol in `fix-bug`**: Updated `.agents/skills/fix-bug/SKILL.md` to enforce explicit separation of hypothesis reproduction from fix application, preventing trial-and-error edits in the main agent context.
- **Updated Swarm Coordination & Documentation**: Updated `CLAUDE.md`, `.harness/team-protocol.md`, `bricks/harness/README.md`, and `docs/bricks/harness.md` to document `@skeptic`, `@docs-scout`, and the automated edit hooks.

## 2.0.2

- **`crossSessionInbound` is no longer set by the harness**: 2.0.1's `"hold"` in the project `.claude/settings.json` blocked swarm hand-offs (a project-manager session assigning work to another session). A repo setting can only tighten this value, so a developer's own `"accept"` could not override it. The key is removed; each developer chooses in `~/.claude/settings.json`. Apps keep their own `settings.json` on upgrade, so delete the line there by hand.
- **`upgrade.dart` skips `.claude/worktrees` and deep trees during backup**: Claude Code worktrees contain full git checkouts. Backing them up recursed into nested backups or exceeded path length limits on Windows (`PathNotFoundException`). The backup step now safely skips `worktrees`, `.git`, `.dart_tool`, and old backups, and handles unreadable entities gracefully.

## 2.0.1

- **`--check-only` no longer hangs in IDE terminals**: VS Code-based terminals export `GIT_ASKPASS`, which beats `core.askPass=` and made `git ls-remote` wait on a credential prompt for a missing or private upstream. The probe now clears `GIT_ASKPASS` and `SSH_ASKPASS`.
- **Valid `crossSessionInbound` value**: `.claude/settings.json` shipped `"notify"`, which Claude Code rejects (allowed: `accept`, `hold`, `refuse`) and reports on every start. It is now `"hold"`: messages from other local sessions wait for your approval, as they already did while the value was ignored. Apps keep their own `settings.json` on upgrade, so change the value there by hand.
- **Upgrade handover runs on the current Dart VM**: `upgrade.dart` now starts the newer engine with `Platform.resolvedExecutable` instead of re-resolving `fvm dart`. In FVM projects the nested `fvm` call could hit a pub-global `fvm.bat` shim whose snapshot was built by another SDK, printing `Can't load Kernel binary: Invalid kernel binary format version` before falling back. The running VM is already the project SDK.

## 2.0.0

- **Multi-Agent Specialist Swarm & Token Shield Architecture**:
  - **Token Shield Configuration (`.claude/settings.json`)**: Configured 1-hour prompt cache TTL (`promptCacheTtl: "1h"`, `subagentPromptCacheTtl: "1h"`), clamped terminal bash outputs to 4,000 characters (`bashOutputMaxChars: 4000`), configured cross-session notification handling (`crossSessionInbound: "notify"`), and configured automatic teammate multiplexing (`teammateMode: "auto"`). Deny rules expanded to block reads on `.dart_tool/`, `build/`, `*.g.dart`, and `*.freezed.dart`.
  - **Context-Slicing Path Rules (`.claude/rules/`)**: Path-scoped architecture rules dynamically load into context only when matching files are edited:
    - `bloc.md`: BLoC stream lifecycle, subject guarding, error mapping, and live search rules.
    - `ui.md`: Zero setState, ScreenUtil in public widgets, ResColors, and AppResponseBuilder.
    - `endpoints.md`: Repository transport boundaries, ApiBaseHelper, and defensive model deserialization.
    - `testing.md`: BLoC behavioral coverage, fake repositories, and RxDart stream test assertions.
  - **Specialist Agent Swarm (`.claude/agents/`)**: Introduced ultra-lean, role-bounded specialist subagents with `omitClaudeMd: true` to prevent prompt cache duplication:
    - `bloc-specialist.md`: Focused on reactive streams, subjects, and BLoC unit tests.
    - `ui-artisan.md`: Focused on design system widgets, ScreenUtil, and theme tokens.
    - `device-qa.md`: Automated mobile device testing via Maestro CLI.
    - `flutter-qa.md`: Streamlined one-shot architecture conformance reviewer.
  - **OpenMob Replacement via Maestro Automation**: Integrated Maestro declarative YAML mobile test runner (`maestro mcp` in `.mcp.json`) and shipped baseline launch flow `.maestro/flows/smoke_launch.yaml`, eliminating token-heavy accessibility tree and screenshot inspections.
  - **Single-Terminal & Multi-Session Swarm Protocol**:
    - `.harness/team-protocol.md`: Documents in-process multiplexing and concurrent multi-session Git worktree workflows (`.worktreeinclude`).
    - `scripts/team/task_handoff.dart`: Manages layer-isolated task handoffs with concurrency locks, session tracking, and atomic file writes in `.harness/tasks/active.json`.
    - `scripts/team/heartbeat.dart`: Safe swarm inspection without triggering uncached wakeups.
  - **Production Repository Recipes (`.agents/skills/add-endpoint/repo-recipes.md`)**: Codified production-tested patterns from real apps:
    - Recipe A: Standard REST CRUD with query param sanitization (`_sanitizeFilters`).
    - Recipe B: Capability mixins (`SoftDeletableRepoMixin`, `ActiveToggleRepoMixin`).
    - Recipe C: Multipart & media upload mixin (`UploadMediaRepoMixin`, form data, MIME detection).
    - Recipe D: Bulk & "all" unpaginated fetches (`all=true` with batching fallback).
    - Recipe E: Binary document and PDF streaming downloads.
    - Recipe F: Cache-aside repository pattern with TTL and memory invalidation.
    - Recipe G: Long-running operation polling with status callbacks.
  - **5-Tier Zero-Token Memory & Learning Architecture**:
    - Replaced the ceremonial task close-out tax with a multi-tier memory system.
    - **Tier 1 (Ambient)**: Claude Code Auto-Memory (`MEMORY.md` + Auto-Dream) for ambient session learnings.
    - **Tier 2 (Structured Knowledge Graph)**: Registered `@modelcontextprotocol/server-memory` in `.mcp.json` and pre-approved `mcp__memory` in `.claude/settings.json` for on-demand knowledge graph entities and observations (0 baseline tokens).
    - **Tier 3 (Path Rules)**: Domain standards dynamically injected via `.claude/rules/*.md`.
    - **Tier 4 (Team Rules)**: Permanent team non-negotiables in `AGENTS.md` §7.
    - **Tier 5 (Offline CLI)**: `scripts/agent/learn.dart` preserved for offline CLI tracking and upstream base contributions.
  - **Fast In-Flight Quality Gate (`scripts/agent/on_edit.dart`)**: Lightning-fast (<1.5s) formatting and analysis check for modified files during active editing.
  - **Expanded Upgrade Engine (`scripts/agent/upgrade.dart`)**: Syncs team scripts, specialist agents, path rules, Maestro flows, worktree configs, and reports missing MCP server configurations.

## 1.8.0

- **Native analyzer plugin support**:
  - `verify.dart`: Removed `dart run custom_lint` step; the Analyzer step (`flutter analyze --fatal-infos`) now executes the native `redux_rxdart_lints` plugin directly.
  - `.claude/settings.json`: Removed legacy `custom_lint` bash execution permissions.
  - `upgrade.dart`: Added `GIT_TERMINAL_PROMPT: 0` to `git ls-remote` to prevent terminal hanging on remote inspection.
  - Skills updated: `fix-bug` (architecture lints reported by Analyzer, added Rule 2 `no_exception_tostring`), `flutter-senior-dev` (architecture and dependencies updated).

## 1.7.4

- **Compiler-enforced Golden Rules:** Added `no_exception_tostring` custom lint to `redux_rxdart_lints` to statically enforce Rule 2 (never displaying `e.toString()` in UI widgets).
- **Tooling optimization:** Deleted `scripts/agent/on_edit.dart` and its Claude Code hook. Synchronous analyzer runs on every file edit added unacceptable latency to the AI loop; agents now rely on the comprehensive `verify.dart` gate at the end of a task.
- **Skill enhancements:** Updated `add-endpoint` skill to explicitly instruct agents to use the Dart MCP `lsp` references tool instead of regex or `grep`.

## 1.7.3

- **Repository patterns & capability mixins.** Expanded Golden Rule 1 in `AGENTS.md` and the `add-endpoint` skill to formally codify repository architecture learned from production apps:
  - **One BLoC, one repo:** a BLoC holds only its own feature repository. Never inject multiple repositories into a BLoC.
  - **Capability composition via mixins:** when multiple features need secondary capabilities (dropdown option fetches, tags, profile info, logout), compose them using `mixin <Capability>Mixin` (`with FooMixin`) rather than `extends OtherFeatureRepo` (which leaks sensitive or unrelated methods).
  - **Sanitized query & body parameters:** dedicated `_filterParams` helper pattern preventing empty strings or null keys (`?search=&tag=`) from reaching backends.
  - **Multipart file uploads:** clean `postFormData`/`putFormData` with `MultipartFile.fromFile`.
  - **Large data & export timeout overrides:** patterns for bulk calls (`all=true`) with `Options(receiveTimeout: ...)`.
  - **Binary / non-JSON responses:** patterns for streaming bytes (e.g. invoice PDFs) with status validation and JSON error envelope parsing.
- **Token & context optimization suite:**
  - **Scoped skill routing:** Scoped down `flutter-senior-dev` description frontmatter to prevent Claude Code and agents from greedily injecting the full architectural skill into context on generic mentions of core terms (e.g. `AppStore`, `ApiResponse`, `golden rules`). Hands-on tasks route directly to specific task skills (`add-feature`, `add-endpoint`, `manage-state`, `build-ui`, `write-tests`, `fix-bug`).
  - **Lazy reference loading:** Explicitly configured entry points to prevent eager loading of `architecture.md`, `planning-checklist.md`, and `base-gaps.md` unless specifically required.
  - **Cheaper & scoped subagent:** Configured `flutter-qa` (`.claude/agents/flutter-qa.md`) with `model: haiku` (drastically reducing subagent token costs) and bounded its review scope to the target feature folder (`lib/features/<name>/`) rather than scanning whole project trees.
  - **Session context hygiene:** Added explicit `/clear` and `/compact` lifecycle rules in `CLAUDE.md` to prevent context bloating past 150k tokens during multi-turn workflows.

## 1.7.2

- **FVM support across all harness scripts and tooling.** Agent scripts (`verify.dart`, `wire_route.dart`, `upgrade.dart`, `on_edit.dart`) and shell wrappers (`verify.sh`, `verify.ps1`) auto-detect `.fvm/` or `.fvmrc` and invoke `fvm dart` / `fvm flutter` / `fvm exec mason` instead of bare `dart` / `flutter` / `mason`. `.claude/settings.json` pre-approves FVM-prefixed commands. `AGENTS.md` and `CLAUDE.md` instruct agents to prefix bare CLI commands with `fvm`. Previously, the harness failed on FVM-managed projects because system Dart was too old for the project's SDK constraint, causing agents to abandon the harness procedures.

## 1.7.1

Upgrade fixes from a real project's 1.5 → 1.6 upgrade, which stayed on an old version, deleted team scripts and dropped team rules.

- **Renders the version you asked for.** `upgrade.dart` renders the harness in a throwaway mason workspace that names `upstream_repo`, so a project `mason.yaml`/`mason-lock.json` pin or a stale global brick can no longer serve an old version (the cause of "upstream is at 1.7.0 but the brick renders 1.6.1" even after `mason upgrade -g`). `--ref <git-ref>` picks a branch, tag or commit; `--brick <dir>` renders a local brick. Offline, it falls back to the registered brick and says so. It never downgrades without `--force`.
- **The new engine applies its own upgrade.** When the rendered harness ships a different `upgrade.dart`, that engine applies the upgrade, so fixes like these take effect on the upgrade that ships them instead of the one after.
- **Never deletes your files.** `scripts/agent/` and shipped skill folders are no longer replaced wholesale: every file the brick ships is written, files older harness versions shipped and later retired are removed (including the stale `.cursor/skills/flutter-senior-dev/` mirror from 1.4.x), and anything else (`check_ids.dart`, `stop-gate.ps1`, notes) is kept and listed.
- **Keeps your `upstream_repo`.** A project pointing `.harness/version.json` at its own fork or mirror keeps it across upgrades; only the stock repositories follow the template.
- **Settings report.** A hook in `.claude/settings.json` that runs a missing script is reported, and so are template hooks and permissions the project's settings lack.
- **Pre-1.6 contracts keep every team line.** Instead of dropping whole sections whose heading the harness once shipped, `AGENTS.md`/`CLAUDE.md` migration drops only lines that a 1.4.0–1.5.1 template actually contained. A rule added inside "Hard Rules", a line added to the "Folder Map" block or a hand-written `AGENTS.md` now lands below the project-rules marker under "Kept from your previous version of this file".
- Upgrading from ≤ 1.7.0: the old engine runs the upgrade, so fetch this one first (see README, "Upgrading from 1.7.0 or older").

## 1.7.0

Task skills and a self-learning loop: agents get a procedure for each kind of work on this architecture, and every session's mistakes become lessons that the next session loads.

- **Seven task skills** (Agent Skills format, in `.agents/skills/` with `.claude/skills/` entry points): `add-feature` (spec-first, from contract to green gate), `add-endpoint` (contract → `ApiConstants` → transport-only repo → defensive model → BLoC → tests), `manage-state` (where state lives, plus BLoC recipes for submit, live search, pagination, one-off events, several loads, dependent calls, local UI state and timers that the base repo's CI compiles, lints and behavior-tests in a generated app; Redux session changes step by step), `build-ui`, `write-tests`, `fix-bug` (symptom → layer table and a fix for every gate step and lint rule) and `evolve-harness`. `flutter-senior-dev` stays the planning and review skill and routes hands-on work to them.
- **Learning loop.** `scripts/agent/learn.dart` keeps `.harness/lessons.md`: `list` (each skill's step 0), `add` (with a duplicate guard), `hit`, `promote` (to a skill overlay `.harness/skills/<skill>.md`, `AGENTS.md` §7, a project skill or `upstream`), `retire`, `review` (ready to promote, reopened, duplicates, stale, orphans, cap) and `upstream` (proposals for the base repository). A promoted lesson that happens again reopens, because the rule it became did not work. Memory-poisoning guard: `add` refuses, and `check` fails on, secrets (tokens, keys, credentialed URLs, `password=`-style assignments) and injected-instruction phrasing; `check` also scans overlays, specs, `active-context.md` and `progress.md` for credentials. `evolve-harness` allows lessons only from verified work or explicit user instructions.
- **`verify.dart`** gains a Lessons step: it fails on a malformed lessons file and prints how many lessons are ready to promote.
- **`AGENTS.md` §4/§6**: skill index, plus the close-out step that records lessons. `CLAUDE.md` lists the skills; `learn.dart` is pre-approved in `.claude/settings.json`. `flutter-qa` ends its review with suggested lesson commands.
- **`upgrade.dart`** replaces every skill the brick ships (listed in `.harness/version.json` → `managed_skills`), removes shipped skills that are no longer shipped, and never touches skills the project created, `.harness/lessons.md` or overlays. It lists template permissions missing from an existing `.claude/settings.json` instead of silently skipping them.
- `references/redux-vs-rxdart.md`: a new `AppState` field (an onboarding flag, a theme) needs the owner's approval, matching `AGENTS.md` §1 and the `AppState` doc comment. Previously it read as allowed by default.
- Upgrading from 1.6.x: run `dart run scripts/agent/upgrade.dart`. Your `.claude/settings.json` is kept, so add `"Bash(dart run scripts/agent/learn.dart:*)"` to its allow list (the upgrade prints this).

## 1.6.1

- **Fix: "Harness is already up to date" on old projects.** Neither repository has git tags, so pre-1.6 `upgrade.dart` always fell back to `1.5.0` and compared it with the `1.5.0` stamp. `--check-only` now reads the version from upstream's `bricks/harness/brick.yaml` (tags are only a fallback) and says so plainly when it cannot reach upstream, instead of claiming "up to date".
- `upgrade.dart` warns when the mason-registered brick is older than upstream (stale `mason add -g` cache), and "Already on X" now points to `mason upgrade -g`.
- Docs: "Upgrading a project from harness ≤ 1.5.x", a 3-step bootstrap, because the old script cannot upgrade itself.

## 1.6.0

Agent discovery, tooling and feedback loops (see `docs/ai-harness-rnd.md` in the base repo for the research behind each change).

- **Claude Code actually loads the harness.** `CLAUDE.md` now imports `@AGENTS.md` (it previously only *mentioned* it, so the golden rules were not in context). The skill gets a `.claude/skills/` entry point and the QA subagent moved to `.claude/agents/` — Claude Code never discovered them under `.agents/`.
- **Dart & Flutter MCP server** registered in `.mcp.json` and `.cursor/mcp.json` (`dart mcp-server`, in the SDK): analyzer, LSP, pub.dev search, hot reload, runtime errors, widget inspector.
- **Edit hook** (`.claude/settings.json` → `scripts/agent/on_edit.dart`): formats and analyzes each edited Dart file and feeds issues back to the agent immediately. Plus a permission allowlist for the safe dev commands and a force-push deny.
- **`verify.dart`**: one cross-platform gate (format → analyze → custom lints → **tests** → snapshot; tests were never part of the gate). `verify.sh` / `verify.ps1` are thin wrappers. `--fast` mode.
- **Snapshot** is deterministic (no timestamp, git log or second analyzer run) and more useful: features without tests, route paths, API endpoints, `AppState` fields, dependencies.
- **`upgrade.dart` rewritten.** Fixed: stamping success when `mason make` failed; overwriting the Android/iOS ids with `com.example.<name>`; duplicating the `@.harness/active-context.md` line on every run; deprecated `::set-output`; no backup of Tier-1 files; versions taken from a git tag instead of the rendered brick. Contracts now merge on an explicit `harness:project-rules` marker; legacy files are migrated. `version.json` records the install vars and an upgrade history.
- **Content corrected against the 1.4.0 project brick**: rule 2 (`userFacingMessage(context)`), rule 8 (cancellation, `retry: fetch`), rule 11 (token scoped to `BASE_URL`, 401 → logout), new rule 13 (ScreenUtil in public widgets, lint-enforced), all four lint rules listed, `architecture.md` rewritten (it described harness 1.1.0), `utils/widgets/common/` → `ui/`, exception list, skill reference paths. The skill now points at `AGENTS.md` instead of restating the rules.
- Docs no longer claim the brick patches `pubspec.yaml`, mirrors to `.cursor/skills/` or auto-detects `project_name`.
- **Repository URLs** still point at the fork (`TheJenilDGohel`) on purpose: upstream `TheJenilDGohel` ships an older `redux_rxdart_lints` that breaks new apps. Switch to upstream right after the upstream merge (checklist in `docs/contributing.md` §6).

## 1.5.1

- **Context bloat reduction**: Tightened `active-context.md` template with enforced line-length caps (Current Focus: 2-3 lines, Recent Tasks: 1-2 lines each, Key Decisions: 1-2 lines each), overflow-to-`progress.md` instructions, Known Issues cleanup rules (delete resolved items), `⏸ deferred by decision` line type, and `commit:pending` anti-staleness guidance.
- **AGENTS.md §7**: Expanded project context rules to match the tighter `active-context.md` guardrails — explicit format constraints, overflow protocol, and Known Issues lifecycle.
- **`progress.md`**: Enforced one-line Conventional Commits format: `[YYYY-MM-DD] type(scope): what, why if not obvious (proof)`. No paragraphs.
- **`snapshot.dart` route de-bloat**: Replaced full route enumeration (`Name → /path | ...`) with route count + pointer to `routes.dart`. Saves thousands of tokens on real apps where `routes.dart` is already the canonical list.

## 1.5.0

- **Autonomous 3-Tier Migration Engine (`scripts/agent/upgrade.dart`)**: Self-contained migration tool allowing consuming projects to upgrade harness bricks without data loss.
  - **Tier 1 (Core Engine & Tools)**: Safely overwrites `scripts/agent/` and `.agents/skills/` with latest templates.
  - **Tier 2 (User Memory & State)**: Strictly protects `.harness/active-context.md` and `.harness/progress.md`—zero loss of ongoing tasks, commit proofs, or architecture decisions.
  - **Tier 3 (Shared Contract)**: Smart-merges `AGENTS.md` and `CLAUDE.md`, preserving custom team sections and project workarounds while adopting upstream rule evolutions.
- **Machine-Readable Version Manifest (`.harness/version.json`)**: Tracks installed brick version, upgrade history, and upstream repository for automated CI bots and AI agents.
- **Universal Migration CLI (`tool/upgrade_harness.dart`)**: Workspace-level tool capable of migrating legacy projects (like pre-1.4.2 apps) with pre-flight safety backups.
- **Opinionated Architecture Stance**: Officially codified the architecture as "The Opinionated Flutter RxDart Base Architecture", emphasizing strict compiler-enforced convention over configuration.

## 1.4.2

- **Hybrid Token-Efficient Memory**: Lean `CLAUDE.md` (~500 tokens) with direct transclusion of `@.harness/active-context.md` for zero-cost cross-session memory retention.
- **Accurate ApiResponse Signatures**: Updated `architecture.md`, `references/api-layer.md`, and `references/ui-conventions.md` to use the canonical sealed subtypes (`InitialResponse`, `LoadingResponse`, `SuccessResponse`, `ErrorResponse`) and replaced all stale `Completed` references.
- **Golden Rule #1 Enforcement**: Fixed erroneous instructions in `api-layer.md` to ensure repositories return raw `Map<String, dynamic>` rather than calling `Model.fromJson`.
- **Flutter 3.27+ Standard Alignment**: Updated design token documentation and `flutter-qa` reviewer checks to mandate `withValues(alpha:)` over deprecated `withOpacity()`.

## 1.4.1

- Flattened skill files directly into `.agents/skills/flutter-senior-dev/` and
  `.cursor/skills/flutter-senior-dev/` (removed nested `references/` directory).
- Prevents Windows 260-character path overflow (`references\*`) during Mason template scanning.
- Pure template brick (zero hooks), deterministic, works out of the box on Windows.

## 1.4.0

- Converted harness to a pure, zero-hook brick by placing `.agents/`, `.cursor/`,
  and `.harness/` directly into `__brick__/`.
- Eliminates hook compilation in Mason git cache, completely bypassing the Windows
  260-character `MAX_PATH` limit (OS error 122) and eliminating terminal hangs.
- Instant, deterministic generation across all platforms in under 100ms.

## 1.3.2

- Generate `CLAUDE.md` programmatically in `post_gen.dart` instead of statically in
  `__brick__/` to prevent Mason interactive conflict prompts when a project already has
  an existing `CLAUDE.md`.
- Prepends harness transclusions to existing `CLAUDE.md` files without overwriting or losing
  pre-existing project instructions.
- Added 5-second timeout to `Process.run('dart', ['format', ...])` in `post_gen.dart` so hook
  execution never hangs if the Dart format process stalls.
- Pre-formatted all scripts in `__brick__/scripts/agent/`.

## 1.3.1

- Fix Windows `mason upgrade` / `mason get` failure caused by hidden dot-directories
  (`.agents/`, `.harness/`) in the brick template tree and recursive directory scanning.
- Moved `.harness/` context store files and `.agents/skills/flutter-senior-dev/` skill
  files into self-contained hook assets (`hooks/assets.dart`), generated programmatically
  by `post_gen.dart`.
- `__brick__/` now contains zero dot-prefixed directories, avoiding Windows wildcard
  expansion errors (`references\*`).
- `post_gen.dart` now mirrors skill files to `.cursor/skills/` using explicit file-by-file
  copy instead of recursive filesystem listing.

## 1.3.0

- Added `.agents/skills/flutter-senior-dev/` — a universal skill that acts as a
  senior Flutter developer for projects on this stack. The skill summarises the
  golden rules, architecture, planning checklist (neutral-mode-first) and known
  base gaps. Auto-discovered by any tool reading `.agents/skills/`.
- `post_gen.dart` mirrors the skill into `.cursor/skills/` for Cursor IDE
  auto-discovery. One canonical source, two discovery paths.
- `CLAUDE.md` now transcluds the skill and its planning/gap references alongside
  `AGENTS.md` and `.harness/` context, so Claude Code gets the full depth.
- The harness now scaffolds agent contracts for three ecosystems from one source:
  universal (`AGENTS.md` + `.agents/skills/`), Claude Code (`CLAUDE.md`), and
  Cursor IDE (`.cursor/skills/` mirror).

## 1.2.0

- Added token-efficient cross-session context memory for AI agents via a new `.harness/` directory.
- `scripts/agent/snapshot.dart`: New script that deterministically scans the project (features, routes, commits, analysis) and generates `system-snapshot.md` without using LLMs.
- `verify.ps1` and `verify.sh`: Now automatically run the snapshot script as the final quality gate step.
- `AGENTS.md`: Added Section 7 with strict rules for agents to read `system-snapshot.md` and maintain `active-context.md` with proof-of-work (commit hashes/file paths) to prevent context hallucination.

## 1.1.0

- `wire_route.dart` now auto-scaffolds the feature via `mason make bloc --feature_name <name>`
  if it doesn't exist yet, before wiring the route. One command instead of two.
- `wire_route.dart` fails loud (instead of silently no-op'ing) when no `switch (settings.name)` /
  `default:` pattern is found to inject into.
- `wire_route.dart` detects incompatible declarative routers (`go_router`, `auto_route`) in
  `pubspec.yaml` and exits with a manual-wiring instruction instead of mis-injecting an
  `onGenerateRoute`-style case.
- `post_gen.dart` now wires the `redux_rxdart_lints` custom_lint plugin into the consuming
  project's `pubspec.yaml` (dev_dependency) and `analysis_options.yaml` (`analyzer.plugins`),
  enforcing Golden Rules #1, #3, #4 at `flutter analyze` time.
- AGENTS.md: documented the above; added section 5 (Golden Rules Are Analyzer-Enforced);
  renumbered Git Commit Policy to section 6.

## 1.0.0

- Initial release: AGENTS.md contract, CLAUDE.md transclusion, `wire_route.dart`,
  `verify.ps1` / `verify.sh` quality gate, install-time project-name detection.
