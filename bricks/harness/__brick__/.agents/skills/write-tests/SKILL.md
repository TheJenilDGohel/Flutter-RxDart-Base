---
name: write-tests
description: Writes and fixes tests for this Flutter Redux + RxDart + Dio app - BLoC stream tests with the generated Fake repo pattern, model parsing tests from real contract JSON, widget tests for content widgets (AdaptiveUnitsApp + l10n test harness), reducer and persistence tests, Flutter integration tests (integration_test/), plus turning acceptance criteria and bug reports into regression tests. Use when asked to add, write, fix or improve tests or coverage, when a test fails, or after any feature or bug fix that lacks one.
---

# Write tests

A test proves a contract the architecture promises: states arrive in order, errors are typed and retryable, nothing emits after dispose, wire data can't crash a screen. Test through public streams and widgets, never private fields.

## 1. What to test
| Layer | Test | When |
|---|---|---|
| BLoC | success, `ApiException` + retry, unexpected error, cancellation, refresh, dispose, recipe edge cases | Always |
| Model | real contract response, missing fields, wrong types | Parses more than id/name |
| Content widget | renders data; empty, badges, disabled buttons | It branches |
| Reducer / persistence | new action, `LogoutAction`, round trip | Any Redux change |
| Repo | skipped (pass-through, linted) | Non-trivial request building only |

Mirrored paths: `test/features/<name>/bloc/<name>_bloc_test.dart` plus `model/` and `widgets/` siblings.

## 2. BLoC tests
`mason make bloc` writes 7 passing tests; extend them. The fake repo queues responses:

```dart
class FakeOrdersRepo implements OrdersRepo {
  final responses = <Future<Map<String, dynamic>> Function()>[];
  int calls = 0;
  @override
  Future<Map<String, dynamic>> fetchOrders({required int page, CancelToken? cancelToken}) {
    calls++;
    return responses.removeAt(0)();
  }
}
```
- Queue success, a thrown `NotFoundException`, or a `Completer` future for timing. Collect with `bloc.page$.listen(states.add)`, `await bloc.fetch(); await pumpEventQueue();`, match with `isA<SuccessResponse<T>>().having(...)`.
- `tearDown(() => bloc.dispose())`; to test dispose, dispose mid-request and assert no throw. `ApiBaseHelper.instance` in a test is a bug.
- Edge cases (recipes in `.agents/skills/manage-state/bloc-recipes.md`): second `submit` while loading → `repo.calls == 1`; search `'a'`, `'ab'`, `'abc'` then wait 350 ms → one call for `'abc'`; failed `loadMore` keeps items and sets `loadMoreError`, `fetch(refresh: true)` during it wins; one failing section leaves the other `SuccessResponse`.

## 3. Model tests
The real response as a `const` map, every field asserted; then missing and `null` fields return defaults, a numeric string (`'12'` for `12`) parses, and a wrong type (`{}` for a list) falls back, all without throwing (rule 12).

## 4. Widget tests
Pump content widgets inside `AdaptiveUnitsApp` and l10n:

```dart
Widget harness(Widget child) => AdaptiveUnitsApp(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
```
Pages create real BLoCs, so test them through the content widget plus BLoC tests. A test touching `ApiConstants` loads an env first: `dotenv.loadFromString(envString: 'BASE_URL=https://api.test')`.

## 5. Redux tests
Reducer: `appReducer(const AppState(), const SetLocaleAction('hi'))`, assert the field and the untouched ones. Persistence: `SharedPreferences.setMockInitialValues({})`, a `Store` with `persistenceMiddleware`, dispatch, `await persistenceIdle`, read the prefs. Keep `test/widget_test.dart` (builds `MyApp` with an in-memory store) green.

## 6. Integration tests (`integration_test/`) & criteria
- **Acceptance criteria & bugs**: Each acceptance criterion in `specs/<feature>.md` gets a test named after it (`'AC2: empty list shows the empty state'`); each bug fix starts with a failing test (`.agents/skills/fix-bug/SKILL.md`).
- **End-to-end journeys**: Use Flutter's built-in `integration_test` SDK package (no external test runners):
  1. Ensure `integration_test: sdk: flutter` is in `dev_dependencies` in `pubspec.yaml`.
  2. Put flows in `integration_test/<journey>_test.dart` with `IntegrationTestWidgetsFlutterBinding.ensureInitialized();` at the top of `main()`.
  3. Initialize test env (`dotenv.loadFromString(...)`), seed `SharedPreferences.setMockInitialValues({...})` or `AppStore.init()`, and pump `MyApp(store: store)`.
  4. Drive real navigation (`tester.tap`, `tester.enterText`, `tester.pumpAndSettle()`) and assert on visible widgets, `Key`s, or `AppRouter` destinations.
  5. Run on a connected device/emulator with `flutter test integration_test/` (or `flutter test integration_test/<journey>_test.dart`). Keep unit/widget tests in `test/` for fast CI (`verify.dart`), and reserve `integration_test/` for critical user journeys (login, checkout, deep links).

## Accessibility regression contracts
Use the generated `test/semantics_regression_test.dart` as a focused example. Widget tests enable and dispose their semantics handle by default; if manually enabling semantics, dispose the extra handle before the test callback exits. Inspect distinct node IDs and labels/roles/checked/enabled state, dispatch the semantic tap action instead of only pointer taps, and test keyboard Tab/Enter where appropriate. Assert the other action did not fire. Include a deliberately merged or disabled negative control. Check responsive and localized states; never call pumpAndSettle while an indeterminate progress indicator is animating. Run the focused test, then the existing full verifier. Record native SDK/device execution separately from static/model checks and never call a widget test WCAG certification.

## 7. Run
Run `flutter test test/features/<name>/` while iterating, and `dart scripts/agent/verify.dart` before done (`--coverage` prints total line coverage). A flaky test is a bug (missing `pumpEventQueue()`, a real timer, a shared singleton): fix it, never skip it, and record the cause in `AGENTS.md` §6.
