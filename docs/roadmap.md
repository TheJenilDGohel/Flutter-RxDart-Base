---
seo_title: "Historical Flutter RxDart Base roadmap"
description: "Review the October 2026 improvement roadmap and planned architecture work as a historical snapshot, with links to current compatibility and implementation guidance."
---

# Improvement Roadmap

!!! note "Historical roadmap snapshot"
    The dated roadmap below preserves project history and intentions, not a statement that every listed utility or feature is still shipped. Use the [current compatibility notes](compatibility.md) and [architecture](architecture.md) for source-backed behavior.

Status (2026-10-03): **Phases 0–6 done; Phase 7 mostly done** (open: `PATCH`, Windows path hardening). Phases 8–11 are tracked below. AI-harness work has its own roadmap in [AI Harness R&D](ai-harness-rnd.md).

Paths below are relative to `bricks/project/__brick__/` unless stated otherwise.

## 1. Summary

The core design is sound: sealed `ApiException` / `ApiResponse`, per-screen BLoC with `CancelTokenOwner`, disciplined brick versioning, and an honest `base-gaps.md`. All historical gaps around false claims, missing CI, or unverified brick outputs have been resolved with automated end-to-end smoke testing (`tool/smoke.dart`), link validation (`tool/docs_check.dart`), GitHub Actions CI matrix (`ci.yml`, `version-gate.yml`), and the AI Agent Harness (v1.7.0: Claude Code-native wiring, Dart MCP server, edit hook, tested upgrades, task skills and a self-learning lessons loop).

## 2. Findings Resolution

### P0: False claims and broken guarantees (All Resolved)

1. ~~**The lint plugin is orphaned.**~~ *(Fixed: Wired `custom_lint` and `redux_rxdart_lints` into project template's `pubspec.yaml` and `analysis_options.yaml` via mustache `{{#include_harness}}`)*
2. ~~**The base breaks its own Rule 3 (zero `setState`).**~~ *(Fixed: Migrated showcase and form toggles to RxDart BLoC pattern with BehaviorSubjects)*
3. ~~**Freshly generated `bloc` output fails quality gate.**~~ *(Fixed: BLoC template imports `api_response.dart` directly; unit test template includes `Fake...Repo` mock with initial stream matcher; all unused fields/imports removed)*
4. ~~**A cancelled request surfaces as an error.**~~ *(Fixed: Added `RequestCancelledException` and proper cancel token handling)*
5. ~~**Non-object bodies escape as `TypeError`.**~~ *(Fixed: Typed network methods in `ApiBaseHelper` with `<dynamic>` to safely accommodate lists and primitive JSON payloads)*
6. ~~**`ApiResponse` subtype names collide.**~~ *(Fixed: Renamed to `ErrorResponse`, `InitialResponse`, `LoadingResponse`, `SuccessResponse`)*
7. ~~**`AppStore` cannot be re-initialised.**~~ *(Fixed: Removed `final` keyword from `_store` to allow clean re-hydration across test suites and hot restarts)*
8. ~~**The SDK constraint is hard-pinned.**~~ *(Fixed: Relaxed to `>=3.0.0 <4.0.0`)*

### P1: Drift, hygiene, developer experience (All Resolved)

- ~~**Doc drift.**~~ *(Fixed: Cleaned up interceptor names, corrected `AppResponseBuilder`, standardized `ui/` component references, eliminated broken code fences in `architecture.md`, and fixed UTF-8 encoding across all docs)*
- ~~**No tests and no CI.**~~ *(Fixed: Added full GitHub Actions CI matrix in `.github/workflows/ci.yml`, `version-gate.yml`, and `docs.yml`)*
- ~~**Duplicated skill and heavy context.**~~ *(Fixed: Harness 1.4.2 trimmed `CLAUDE.md` to ~48 lines (~500 tokens), using `@.harness/active-context.md` transclusion for lean cross-session memory without context bloat)*
- ~~**`snapshot.dart` and `verify`.**~~ *(Fixed: Quality gates verified; deterministic smoke testing added)*
- ~~**`wire_route.dart`.**~~ *(Fixed: Scaffolds feature and injects routes cleanly with validation)*
- ~~**Deprecated UI methods.**~~ *(Fixed: Replaced `.withOpacity(...)` with Flutter 3.27+ `.withValues(alpha: ...)`)*
- ~~**RenderFlex overflow in buttons.**~~ *(Fixed: Wrapped `CommonButton` label in `Flexible` + `TextOverflow.ellipsis`)*
- ~~**No contributor entry point at repo root.**~~ *(Fixed: Added root `AGENTS.md` and `CLAUDE.md` pointing maintainers and agents to `docs/contributing.md`, `tool/smoke.dart`, and `tool/docs_check.dart`)*

---

## 3. Plan & Implementation Status

- [x] **Phase 0: Baseline Smoke Test**
  - Added `tool/smoke.dart`: Runs `flutter create` -> `mason make project` -> `mason make bloc` -> `dart format` -> `flutter analyze` -> `flutter test` -> `custom_lint`.
  - Resolution: 100% pass on Windows and Linux CI.

- [x] **Phase 1: Template Correctness**
  - Resolved P0 items 3-8: clean generated code, `RequestCancelledException`, list handling in `ApiBaseHelper`, sealed `ApiResponse` subtypes, re-initializable `AppStore`, relaxed SDK constraints.
  - Bumped `project` to `1.2.0` and `bloc` to `1.1.0` with full CHANGELOGs.

- [x] **Phase 2: Analyzer & Custom Lint Enforcement**
  - Wired `custom_lint` and `redux_rxdart_lints` into project templates without fragile hooks.
  - Rules 1, 3, and 4 enforced at compile time.

- [x] **Phase 3: CI & Verification Automation**
  - GitHub Actions matrix running smoke tests, lint package validation, format checks, and analyzer gates.
  - Version-gate workflow ensuring any template change includes a version bump and CHANGELOG entry.
  - `tool/docs_check.dart` validating markdown link integrity across all files.

- [x] **Phase 4: Base DX Upgrades**
  - Isolated BLoC unit testing template with `Fake...Repo` mock and stream matchers.
  - `CancelTokenOwner.createNewToken()` returns the instantiated token for direct assignment.
  - Button text overflow resilience.

- [x] **Phase 5: Harness Diet**
  - Harness is a pure template brick with zero hooks (since 1.4.x).
  - `CLAUDE.md` condensed to ~48 lines (~500 tokens).
  - Cross-session memory handled via `@.harness/active-context.md`.

- [x] **Phase 6: Release Hygiene**
  - Synced all READMEs (`README.md`, `bricks/*/README.md`, `packages/*/README.md`).
  - Added repository root `AGENTS.md` and `CLAUDE.md`.
  - All `docs/` and brick cross-references passing link check.

---

## 4. Pending Horizons & Major Evolution Roadmap (v2.0)

The following major milestones track architectural enhancements, enterprise capabilities, and ecosystem expansions identified from real-world usage and [base-gaps.md](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/harness/__brick__/.agents/skills/flutter-senior-dev/base-gaps.md).

### ⏳ Phase 7: Core Scaffolding Hardening & Template Alignment
*Objective: Eliminate template runtime bugs, decouple generated presentation layers, and resolve networking omissions.*

- [x] **BLoC Request Cancellation Guard** *(done in bloc 1.2.0)*:
  - Update `{{feature_name}}_bloc.dart` template to explicitly check `e is! RequestCancelledException` in the `ApiException` catch block. Prevent aborted requests from surfacing as UI errors.
  - Wire `retry: fetchData` callback directly into `ApiResponse.error(e, retry: fetchData)` so retry action handlers work automatically.
- [x] **Decoupled Feature Page & Content Widget** *(done in bloc 1.2.0)*:
  - Update `{{feature_name}}_page.dart` to trigger `_bloc.fetchData()` in `initState()`.
  - Wire `AppResponseBuilder<{{feature_name.pascalCase()}}Model>` into the page body.
  - Refactor `{{feature_name}}_content_widget.dart` to receive pure domain model data (`{{feature_name.pascalCase()}}Model`) instead of holding a direct reference to the BLoC.
- [ ] **Network Method Completeness (`PATCH`)**:
  - Implement HTTP `patch()` in `ApiBaseHelper` for partial resource updates.
- [x] **Server Error Message Extraction** *(done in project 1.4.0)*:
  - Enhance `ErrorMappingInterceptor` to extract backend error messages from `err.response?.data` (e.g. `data['message']` or `data['errors']`) for 400, 401, 404, 409, and 500 status codes rather than falling back to generic Dio messages.
- [x] **De-duplicate AppScaffold** *(done: only `lib/utils/widgets/ui/app_scaffold.dart` remains)*:
  - Remove redundant `lib/utils/widgets/app_scaffold.dart`, consolidating to `lib/utils/widgets/ui/app_scaffold.dart`.
- [ ] **Windows Path Length & Mason Cache Hardening**:
  - Windows default Git cache paths (`%LOCALAPPDATA%\Mason\Cache\git\<repo>_<base64>_<hash>\`) consume ~191 characters, leaving only 67 characters before hitting the Win32 `MAX_PATH` (260-char) limit.
  - Document required Windows developer setup: configure `MASON_CACHE` to a short root (e.g. `C:\.mason`).
  - Evaluate future path compaction for deep brick templates (such as flattening `widgets/view/.../bloc` or colocating widget helper BLoCs) without compromising Rule 3 (zero `setState`).
- [x] **Comprehensive Unit Test Templates** *(done in bloc 1.2.0: 7 tests per feature)*:
  - Expand `{{feature_name}}_bloc_test.dart` to assert stream emission sequences (`loading` -> `completed`, and error state handling with mocks).

---

### ⏳ Phase 8: Enterprise Session, Security & Resilient Networking
*Objective: Upgrade auth session management to enterprise grade, support streaming/AI workloads, and fix payload injection.*

- [ ] **401 Token Refresh & Auto-Logout Flow** *(auto-logout on a 401 shipped in project 1.4.0; refresh is open)*:
  - Implement single-flight token refresh mutex in `AuthInterceptor`.
  - Queue concurrent requests during active refresh and replay upon token renewal.
  - Automatically dispatch `LogoutAction` and trigger route transition on unrecoverable 401/403 session expiration.
- [ ] **Strict Backend Compatibility**:
  - Remove unconditional JSON body mutation in `PlatformInjectorInterceptor` (move `{"platform": "app"}` to custom HTTP headers or opt-in configuration) to avoid 400 schema validation errors on strict backends.
- [ ] **Streaming & LLM Response Support**:
  - Add streaming call to `ApiBaseHelper` using Dio `ResponseType.stream` returning a chunked `Stream<String>` for Server-Sent Events (SSE) and AI model inference.
- [ ] **File Download with Progress Tracking**:
  - Add `download()` method to `ApiBaseHelper` supporting local disk writes and download progress callbacks.
- [ ] **Localized Exception Mapping Expansion**:
  - Expand `ApiExceptionUIExt` and ARB localization files to provide distinct user-facing messages for `BadRequestException`, `NotFoundException`, `ConflictException`, and `RequestTimeoutException`.

---

### ⏳ Phase 9: Dynamic Theming, Responsive Layouts & Offline Queue
*Objective: Multi-theme persistence, cross-device form factor support, and resilient offline capabilities.*

- [ ] **Dynamic Dark Mode & Theme Persistence**:
  - Add `ThemeMode` (light, dark, system) to Redux `AppState` and persist to storage.
  - Introduce dark color tokens in `ResColors` and configure `darkTheme` + `themeMode` in `MaterialApp`.
- [x] **Adaptive Form Factors & Multi-Screen Support** *(project 2.0.0)*:
  - `WindowSize` (Material 3 classes) and `AppContentWidth`; ScreenUtil runs 1:1 from 600dp and follows resizes.
- [x] **Replace `flutter_screenutil`** (no release since May 2024) *(project 2.1.0)*:
  - `packages/adaptive_units`: the same API, widgets-only import, 1:1 from 600dp, working `minTextAdapt`, private widgets rebuilt. Rule 13 now only fires on `flutter_screenutil`.
- [x] **Material as a package** *(project 2.1.0, bloc 1.3.0)*: templates import `material_ui`; `mason make bloc` matches the app's import.
- [ ] **Publish `adaptive_units` to pub.dev** and switch the template from the git tag to `^0.1.0`.
- [ ] **Offline-First Mutation Queue**:
  - Integrate local storage abstraction (Drift/Hive) in `lib/services/`.
  - Introduce an offline write queue that serializes mutations during network loss and replays them when connectivity resumes.
- [x] **Declarative Routing / GoRouter Integration** *(project 2.0.0, harness 2.6.0)*:
  - `go_router` is the base router; `wire_route.dart` adds `GoRoute` entries and still wires older `onGenerateRoute` apps.

---

### ⏳ Phase 10: Brick Ecosystem Expansion & Custom Lint Guardrails
*Objective: Scaffold common repetitive modules and expand analyzer-enforced architecture rules.*

- [ ] **`model` Brick**:
  - Scaffolds immutable DTOs with defensive JSON type casting (Golden Rule #12) or optional `freezed` / `json_serializable` support.
- [ ] **`list_bloc` / `pagination` Brick**:
  - Scaffolds infinite scrolling, page/cursor pagination, pull-to-refresh, empty states, and debounced live search (`PublishSubject<String>` with `.debounceTime()`).
- [ ] **`auth` Brick**:
  - Scaffolds a complete auth module (Splash, Login, Register, Forgot Password, Secure Token Storage, and Redux session dispatching).
- [ ] **`redux_rxdart_lints` Custom Lint Expansion**:
  - Add analyzer rule enforcing `$` suffix on public BLoC streams (Golden Rule #8).
  - Add analyzer rule enforcing `CancelTokenOwner` mixin on all classes ending with `Bloc`.
  - Add analyzer rule requiring proper resource disposal in `dispose()` (closing subjects, cancelling subscriptions).
  - Add analyzer rule forbidding direct `*Repo` instantiation inside UI presentation widgets.

---

### ⏳ Phase 11: Knowledge Graph & Structural Intelligence
*Objective: Auto-generated architectural graph for token-efficient AI context and human-readable architecture visualization. Real-world data shows AI agents waste 60–80% of context windows on orientation (file discovery, re-reading); a deterministic graph reduces orientation tokens by ~97% (from ~19,000 to ~500 tokens per task).*

- [ ] **`graph.dart` Architecture Extractor**:
  - Dart `analyzer`-based extraction of features, BLoCs, repos, models, routes, Redux actions, shared widgets, and interceptor chain.
  - Outputs `.harness/project-graph.json` — machine-readable JSON with typed nodes (feature, bloc, repo, model, route, redux_action, shared_widget) and typed edges (depends_on, parses_with, registered_at, dispatches, uses_widget, calls_endpoint, exposes_stream).
  - ~500 tokens for a 10-feature app (vs ~19,000 tokens for raw file reading).
  - Deterministic, LLM-free — extracts from AST, never manually curated, cannot go stale.
  - Integrated into `verify.ps1` / `verify.sh` as a final quality gate step.
- [ ] **Graph-Aware AGENTS.md & CLAUDE.md**:
  - Section 7 update: instruct agents to read `project-graph.json` before file scanning.
  - `CLAUDE.md` transclusion of `.harness/project-graph.json` for zero-cost graph injection.
- [ ] **Graph-Aware Skill Update**:
  - Update `flutter-senior-dev` SKILL.md to teach graph-first navigation: "follow edges, not files."
  - Structural questions (dependencies, blast radius, widget reuse) answered from graph, not grep.
- [ ] **Mermaid Visualization (Optional)**:
  - Auto-generate architecture diagrams from `project-graph.json` as Mermaid in a `project-architecture.md`.
  - For human onboarding and documentation — not for AI consumption.
