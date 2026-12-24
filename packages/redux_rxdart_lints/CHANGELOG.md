# Changelog

## 0.7.0

- Add feature_layer_boundaries for direct resolved import/export and part edges. Reject UI-to-repository/transport, BLoC-to-UI, reverse model dependencies and cross-feature imports; keep shared interfaces, response/error types and repository cancellation tokens valid.

## 0.6.3

- Remove `runInShell: true` from `tool/check_fixture.dart` so `dart analyze --format=machine` receives its arguments on POSIX runners, and remove the hardcoded `plugins:` path from `example/analysis_options.yaml`.

## 0.6.2

- `tool/check_fixture.dart` resolves the active Dart/Flutter SDK binaries (`Platform.executable`) and avoids duplicate `plugins:` blocks.

## 0.6.1

- Updated dependencies to `analyzer: ^14.7.0` and `analysis_server_plugin: ^0.3.26` for Flutter 3.50 / Dart 3.14 compatibility.

## 0.6.0

- `no_fetch_without_token` follows calls from `fetch()` into the BLoC's own methods (up to four levels, cycles stop), so a delegating `fetch() => _load(tab)` that renews a token in the loader passes, including `KeyedCancelTokens.createNewToken(key)` for one token per tab. Fixture cases for delegation, keyed tokens, a dead end and a cycle.

## 0.5.0

- Added `no_with_opacity` rule: flags `.withOpacity()` in widgets and recommends `Color.withValues(alpha: ...)` or design system tokens.
- Added `no_unclosed_subject` rule: flags unclosed RxDart subjects (`BehaviorSubject`, `PublishSubject`, `ReplaySubject`) in BLoC classes without `.close()` in `dispose()`.
- Added `no_fetch_without_token` rule enforcing Golden Rule #8: BLoC `fetch()` methods must call `createNewToken()` to guarantee request cancellation.

## 0.4.0

- Ported from `custom_lint` to the native Dart analyzer plugin framework (`analysis_server_plugin ^0.3.24` / `analyzer ^14.5.0` on Dart ^3.11).
- Runs directly via `dart analyze`, `flutter analyze`, and IDE analysis servers through top-level `plugins:` in `analysis_options.yaml`.
- Removed pubspec dependency requirement on `custom_lint` and `redux_rxdart_lints`.
- Added `tool/check_fixture.dart` to test example fixture diagnostics against the native plugin.

## 0.3.0

- Added `no_exception_tostring` rule enforcing Golden Rule #2: Widgets must show errors with `error.userFacingMessage(context)` instead of displaying `e.toString()`.

## 0.2.1

- SDK floor lowered to Dart ≥ 3.9 (what `analyzer ^8.4` needs). 0.2.0 required Dart ≥ 3.13, which blocked projects on Flutter ≤ 3.44.

## 0.2.0

- All rules match on the path relative to `lib/` instead of the absolute path, fixing false positives/negatives caused by checkout location (e.g. a CI workspace named `/repo/`, or a parent folder named `utils/`).
- `no_rxdart_in_ui`: `utils/widgets/` is now checked (it is UI); `networking/` and `services/` are allowed; `export` directives are checked too.
- `no_setstate_in_widget`: only flags calls resolving to Flutter's `State.setState`; the `utils/widgets/ui/` exemption is now documented.
- `repo_transport_only`: also flags `fromMap`, constructor and static tear-offs (`.map(Model.fromJson)`), and `*_repo.dart` / `*_repository.dart` / `repository/` files.
- `no_screenutil_in_private_widget`: only flags extensions declared by `flutter_screenutil`; detects any private `Widget` subtype (e.g. `ConsumerWidget`, `HookWidget`) through the type hierarchy.
- Added the `example/` fixture project with `expect_lint` cases for every rule, run in CI. Removed the never-executed `test/no_set_state_test.dart`.
- Dart SDK floor `^3.13.0`.

## 0.1.0

- Initial rules: `no_rxdart_in_ui`, `no_setstate_in_widget`, `repo_transport_only`, `no_screenutil_in_private_widget`.
