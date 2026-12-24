---
seo_title: "Redux and RxDart state ownership in Flutter"
description: "Choose Redux, a domain service, an RxDart BLoC or local widget state according to data lifetime, persistence and screen ownership."
---

# State ownership

The base chooses **where data lives by lifetime**, not by how many widgets happen to consume it.

| Question | Owner | Example |
| --- | --- | --- |
| Must the value survive a cold app restart as part of the session? | Redux `AppState` | Token, user data, locale |
| Is it shared across screens but not persisted as session data? | Domain service | Unread notification count, live feed |
| Is it local to a screen or interaction? | One screen RxDart BLoC | Fetch result, search, validation, pagination |

## Redux: session only

The actual `AppState` has three fields: `authToken`, `userData` and `locale`. The generated `AppStore.init()` hydrates them before the app starts. `persistenceMiddleware` serializes disk writes. `LogoutAction` clears token and user data, while retaining locale.

Changing theme, screen filters or search input does not make it session state. Keep that data in the appropriate screen or service. The secure-storage option moves credentials to platform-protected storage; review your application's security requirements rather than assuming the default preferences store is a secret vault.

## Domain services: shared reactive state

Use a service under `lib/services/` to own an in-memory value consumed by several screens. Expose a plain Dart stream to its consumers, like a broadcast stream for a notification count. The exact domain service implementation depends on your application; the generated service folder ships device-info and notification stubs.

## BLoC: one screen, one lifecycle owner

The generated `ProfileBloc` pattern owns a seeded `BehaviorSubject<ApiResponse<ProfileModel>>` and exposes `Stream<ApiResponse<ProfileModel>> data$`. A page creates its BLoC, subscribes via `AppResponseBuilder`, and calls `dispose()` when the screen is no longer needed.

A fetch starts with `createNewToken()`, which cancels the earlier request. Pull-to-refresh keeps an existing success response visible. Cancellation isn't a user-facing error. The BLoC closes subjects, cancels requests and disposes subscriptions.

## Common decisions

- **Search box:** page owns the text controller; BLoC owns query processing, loading/error states and debouncing.
- **Session edit:** BLoC produces the model, UI dispatches the Redux action once it renders according to the contract.
- **Background feed:** service owns the feed; screen observes it and manages its own presentation lifetime.
- **Toast/navigation:** use a one-off BLoC event, listened to by the page with lifecycle-safe subscription disposal.

Explore [the complete architecture reference](../architecture.md), [first feature](first-feature.md) and [source-backed recipes](recipes.md). The generated app's `AGENTS.md` is the canonical contract for the golden rules.
