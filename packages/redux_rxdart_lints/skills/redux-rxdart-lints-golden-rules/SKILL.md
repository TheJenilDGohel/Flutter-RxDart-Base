---
name: redux-rxdart-lints-golden-rules
description: "Architecture rules and lint diagnostics enforced by redux_rxdart_lints for Flutter apps using Redux, RxDart, and Dio"
---

# redux_rxdart_lints — Golden Rules & Diagnostics

`redux_rxdart_lints` is a custom Dart analyzer plugin enforcing the core architectural invariants of the Redux + RxDart + Dio architecture at analyze time.

## Enforced Rules

### 1. `no_rxdart_in_ui`
- **Rule**: RxDart types (`BehaviorSubject`, `PublishSubject`, `ReplaySubject`, `CompositeSubscription`) and stream transformations (`debounceTime`, `switchMap`, etc.) belong strictly inside BLoCs, never inside UI widget classes.
- **Fix**: Move subjects and reactive operators into the feature's BLoC and expose clean output streams or Redux state slices to the UI.

### 2. `no_setstate_in_widget`
- **Rule**: Local `setState()` calls are forbidden in UI widgets.
- **Fix**: Dispatch actions to the Redux store or send events to a BLoC sink. Let the UI re-render reactively from `StoreConnector` or BLoC streams.

### 3. `no_unclosed_subject`
- **Rule**: Every `Subject` declared inside a BLoC must have its `.close()` method invoked inside the BLoC's `dispose()` lifecycle method.
- **Fix**: Call `_subject.close()` in `dispose()`.

### 4. `no_with_opacity`
- **Rule**: Do not use `color.withOpacity(alpha)`. It allocates new Color objects and causes unnecessary repaints.
- **Fix**: Use `Color.fromARGB((alpha * 255).round(), r, g, b)` or wrap the subtree in an `Opacity` widget.

### 5. `no_exception_tostring`
- **Rule**: Never expose raw `e.toString()` error descriptions directly to user-facing UI widgets or alerts.
- **Fix**: Map exceptions to user-friendly localization strings or standardized error view-models.

### 6. `no_fetch_without_token`
- **Rule**: Authenticated network API endpoints must include authentication token headers.
- **Fix**: Ensure Dio interceptors or repository request callers attach auth bearer credentials.

### 7. `repo_transport_only`
- **Rule**: Repositories are strictly for data transport, API interaction, and serialization/mapping. They must never maintain mutable application state.
- **Fix**: Move state mutation and storage into Redux reducers/middleware or BLoC state subjects.

### 8. `no_screenutil_in_private_widget`
- **Rule**: Avoid referencing legacy `ScreenUtil` in private `const` widget constructors where factor changes fail to trigger rebuilds.
- **Fix**: Use `adaptive_units` which safely rebuilds private widgets on window factor transitions.

### 9. `feature_layer_boundaries`
- **Rule**: Direct feature imports, exports and parts cannot cross feature boundaries or reverse the UI → BLoC → repository dependency direction. UI cannot directly import raw transport, and models cannot depend on UI, BLoCs or repositories.
- **Fix**: Use the owning feature BLoC, shared interfaces outside features, and typed response/error/cancellation helpers; do not hide layer violations behind re-exports.
