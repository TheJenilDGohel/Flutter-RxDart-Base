---
seo_title: "Standalone GraphQL Flutter RxDart Base Mason brick"
description: "Generate a complete independent Flutter GraphQL app with Redux session, RxDart BLoCs, typed operations, auth, routing, localization and tests."
---

# GraphQL Base brick (0.1.1)

A complete standalone Flutter RxDart Base project that uses GraphQL for every API operation. This is an **alternative to the project brick**, not an add-on. It generates the Flutter platform projects (Android, iOS, web), Redux session, per-screen RxDart BLoCs, GraphQL auth/queries/mutations, routing, localization, responsive UI, analyzer rules, tests and a GraphQL-native agent contract. The existing project/bloc/harness generators are unchanged and should not be combined with this base.

The 0.1.1 shared UI update preserves accessible names, status and independent actions. Run `flutter test test/semantics_regression_test.dart` for focused semantic-node, keyboard and localized-state coverage; device-level assistive technology still requires separate verification.

## Quick start

Flutter >= 3.47.8 / Dart >= 3.13.7, Mason CLI, and Flutter platform tooling.

```sh
dart pub global activate mason_cli
mason add -g graphql --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/graphql
mkdir my_app
cd my_app
mason make graphql --project_name my_app --android_package_name com.example.myapp --ios_bundle_id com.example.myapp --include_secure_storage true --on-conflict overwrite
dart scripts/agent/verify.dart
flutter run
```

Start in a genuinely empty folder. The pre-generation hook creates Flutter's platform scaffold; the overwrite option replaces only these freshly generated placeholders with the full GraphQL base. It refuses an existing app. No prior `flutter create` or other brick is necessary.

## Architecture

```text
Widget -> screen RxDart BLoC -> transport-only repo -> typed operation -> GraphqlClient
                                          Redux owns session and locale only
```

- `lib/networking/`: one fixed HTTPS GraphQL endpoint, typed documents/variables/decoders, typed failures and a single injected client. Dio is used solely as the underlying HTTP transport.
- `lib/features/auth/`: illustrative sign-in mutation; typed session, BLoC and UI. A single Redux action commits the successful session atomically.
- `lib/features/graphql_example/`: an authenticated query and mutation with cancellation and single-flight writes; screen owns the BLoC lifecycle.
- `lib/redux/`, `resources/`, `utils/`, `l10n/`: same architectural conventions for session, theme/design tokens, adaptive sizes, navigation, reusable UI and localization.
- `AGENTS.md`, `scripts/agent/verify.dart`: standalone GraphQL-specific rules and quality gate. The original REST harness and BLoC brick are not installed. Copy the GraphQL example's feature structure for new features.

## Configure your backend

Set `GRAPHQL_ENDPOINT` in `.env` to your server's exact HTTPS endpoint and restart. The default placeholder is disabled; nothing is sent on app launch. The generated `schema.graphql` is an **illustrative contract**, not a backend. Change sign-in and feature operations, variables and model decoders to match your own schema.

Never bundle private secrets in `.env`. Secure storage is the default for session tokens/profile; opting out makes authentication memory-only, keeping locale persistence. On the web, use HTTPS and configure your API's CORS allowlist and authorization policy. The endpoint must not redirect. This sample's sign-out clears the local session; adapt it to your backend's revocation mutation if required. Refresh-token rotation and server-side authentication are backend-specific and not fabricated.

## Error and state policy

HTTP 401/403, other HTTP failures, malformed responses, network/cancellation, and HTTP-200 GraphQL errors are distinguished. Known GraphQL permission extension codes are mapped to safe localized categories. Partial data plus errors is rejected; raw server error messages and credentials are never shown. Queries cancel stale reads; writes are single-flight, never automatically retried. Cancellation is not rollback. Authorization belongs on the server.

The initial base supports HTTP queries and mutations; subscriptions, normalized cache, schema code generation, offline writes and a real hosted backend are intentionally outside this initial release. Tests use a deterministic adapter and a full sample widget journey. Use your actual backend to validate its schema, authorization and deployment before production.
