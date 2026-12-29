# AI Agent Contract & Architecture Standards

Read by every coding agent (Claude Code, Codex, Cursor, Copilot, Gemini CLI, ...).
Rules marked 🔒 are enforced by `redux_rxdart_lints` (lint name in backticks) and fail the quality gate; the lint message is the explanation. The lints need Dart 3.13+; `verify.dart` warns when they are not running, and then you check those rules yourself.

## 1. Architecture: Hybrid Redux + RxDart + Dio
- **Redux (global)**: session data that must survive a restart — `authToken`, `userData`, `locale`. Nothing else.
- **RxDart BLoC (per screen)**: fetch state, forms, pagination, search, toggles.
- **Dio**: default `dart:io` adapter (native stack opt-in: repo recipe I), fixed interceptor order — Auth → PlatformInjector → Retry → ErrorMapping. Never reorder.

## 2. Golden Rules
1. 🔒 **Repository is transport only** (`repo_transport_only`): call `ApiBaseHelper`, return the raw `Map<String, dynamic>`, no `fromJson`/`fromMap` in `repo/`. One BLoC, one repo; share capabilities with `mixin <Capability>Mixin`, never `extends OtherFeatureRepo`.
   - `// ❌ BAD:  Future<User> get() async => User.fromJson(await helper.get(...));`
   - `// ✅ GOOD: Future<Map<String, dynamic>> get() => helper.get(...);`
   - _Only this rule keeps a BAD/GOOD pair (`tool/eval.dart` requires one); the lints explain the rest._
2. 🔒 **BLoC owns logic and state** (`no_exception_tostring`): parse with `Model.fromJson`, emit `ApiResponse<T>`; show errors with `error.userFacingMessage(context)`.
3. 🔒 **Zero `setState`** in feature widgets (`no_setstate_in_widget`); drive UI from streams. Only `lib/utils/widgets/ui/` primitives hold purely visual state.
4. 🔒 **Zero RxDart outside BLoCs** (`no_rxdart_in_ui`): widgets consume plain `Stream<T>` / `ApiResponse<T>`.
5. **Rule of 2**: a widget used in ≥ 2 places moves to `lib/utils/widgets/ui/`.
6. **Presentation**: standard `Scaffold` by default; `AppScaffold` when the shared chrome is wanted.
7. **Forms**: the `StatefulWidget` owns and disposes its `TextEditingController`s and passes values to BLoC methods (`_bloc.submit(email: _email.text)`).
8. 🔒 **Fetch** (`no_fetch_without_token`): `Future<void> fetch({bool refresh = false})`, `createNewToken()` first, ignore `RequestCancelledException`, emit errors with `retry: fetch`. Live search: `PublishSubject<String>` + `.debounceTime(300ms).distinct()`.
9. **One-off UI events** (toast, navigation): a `PublishSubject` in the BLoC, subscribed in `initState()`, cancelled in `dispose()`.
10. **Redux bridge**: the BLoC emits the new model; the UI dispatches to the store after it renders.
11. **Auth**: `AuthInterceptor` attaches the bearer token only to the `BASE_URL` host. A 401 while a token is held dispatches `LogoutAction` once (`ErrorMappingInterceptor`) — no per-screen 401 handling. There is no refresh token by default; silent refresh is opt-in (recipe H in `.agents/skills/add-endpoint/repo-recipes.md`).
12. **Defensive JSON parsing**: a wrong wire type falls back, never throws: `switch (json['id']) { final num v => v.toInt(), final String v => num.tryParse(v)?.toInt() ?? 0, _ => 0 }`, `json['name']?.toString() ?? ''`, `switch (json['items']) { final List<Object?> v => v, _ => const <Object?>[] }`, `DateTime.tryParse(json['at']?.toString() ?? '')`. A bare `as` cast (`as num?`, `as List?`, `as Map?`) throws on a wrong type.
13. 🔒 **`flutter_screenutil` units only in public widgets** (`no_screenutil_in_private_widget`): it skips private widgets on resize. The base's `adaptive_units` (same API) rebuilds them.
14. 🔒 **No `withOpacity`** (`no_with_opacity`): use `withValues(alpha: ...)` or a colour token.
15. 🔒 **Dispose all RxDart subjects** (`no_unclosed_subject`): close every subject in `dispose()`.
16. 🔒 **Feature dependency direction** (`feature_layer_boundaries`): feature UI may use its own BLoC and models, not repositories or raw transport. BLoCs cannot import UI or transport clients; repositories cannot import UI/BLoCs; models cannot depend on those layers. Share cross-feature capabilities outside feature directories. Response/error/cancellation helpers and repository Dio CancelTokens are allowed.

**Accessibility is a UI acceptance contract, not a lint.** Preserve native semantics, localized names, roles, focus and disabled/busy states. Keep independent actions separately reachable; never merge or hide real controls. Label fields and status. Test semantic nodes/actions, negative controls, keyboard and responsive/localized states; see the build-ui and write-tests skills. Native device QA is still required.

## 3. Before Writing Network Code
Look for `*.postman_collection.json`, then OpenAPI/Swagger, then docs. Ingest contracts with `dart .agents/skills/add-endpoint/scripts/ingest_contract.dart <contract.json> --scaffold <endpoint>` to generate models with defensive parsing, mock fixtures, and endpoint constants. Add endpoints to `lib/networking/api_constants.dart`. Never guess a response shape — ask if no contract exists.

## 4. Tooling for Agents
- **Find, don't sweep**: symbols and types via `mcp__dart` (LSP), routes in `lib/utils/router/app_router.dart`, features in `lib/features/`. Never read `*.g.dart`, `*.freezed.dart`, `build/`, `.dart_tool/`. Read files over 30k chars by range. Recipe files (`*-recipes.md`) are long: grep `^## ` for the section and read only that range.
- **Layer rules**: `.claude/rules/*.md` (Cursor: `.cursor/rules/*.mdc`) load only when matching files are touched.
- **Skills** (`.claude/skills/`, mirrored in `.agents/skills/`): `add-feature`, `add-endpoint`, `manage-state`, `build-ui`, `write-tests`, `fix-bug`, `flutter-senior-dev` (planning, review). Load the one that fits instead of spawning subagents.
- **Checks, cheapest first**: `mcp__dart` analyze while editing → `flutter test test/features/<name>/` while iterating → `dart scripts/agent/verify.dart` (env guard, ARB parity, format, `flutter analyze --fatal-infos`, `flutter test`; `--fast` skips tests, `--coverage` prints coverage) before finishing.
- **Scaffold a feature**: `mason make bloc --feature_name <snake_case>`, then add its route in `lib/utils/router/routes.dart` and `lib/utils/router/app_router.dart`.
- **Integration tests**: end-to-end journeys live in `integration_test/` using Flutter's `integration_test` package (`flutter test integration_test/`).
- **MCP** (`.mcp.json`): `dart`. **FVM**: with `.fvm/` or `.fvmrc`, prefix commands with `fvm` (`verify.dart` detects it).

## 5. Git & Task Specs (`specs/`)
- Never commit or push unless asked. Run `dart scripts/agent/verify.dart` first.
- Conventional Commits: `feat(<feature>): ...`, `fix(...)`, `refactor(...)`, `chore(...)`.
- **Project awareness**: Use `git log` for what was done and `specs/<feature>.md` (see `specs/README.md`) for pending acceptance criteria. Delete completed specs once merged; Git keeps history.
- For tasks with a reviewer-approved intent JSON and acceptance tests committed before implementation, run `dart scripts/agent/intent.dart --base <approved-sha> --contract specs/<task>.intent.json` as well. Do not choose a replacement baseline or edit the approved tests without review.

<!-- harness:project-rules — Everything below this line is yours. -->
## 6. Project-Specific Rules
_Add team conventions, backend quirks, and decisions that every agent must follow._
