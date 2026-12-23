---
seo_title: "GraphQL Mason brick for Flutter RxDart Base"
description: "Add optional typed GraphQL operations, dedicated transport, token injection and RxDart feature state to a generated Flutter app."
---

# GraphQL brick (0.1.0)

Optional GraphQL transport plus a query/mutation example for a generated Flutter RxDart Base app. REST stays untouched. Uses existing Dio and RxDart dependencies, not the REST client's interceptors or state cache.

## Install

Use the base's supported Flutter/Dart toolchain and Mason CLI. From your generated app:

```sh
mason add -g graphql --git-url https://github.com/TheJenilDGohel/Flutter-RxDart-Base.git --git-path bricks/graphql
mason make graphql --project_name my_app --on-conflict skip
dart format lib/graphql lib/features/graphql_example test/graphql
flutter analyze --fatal-infos
flutter test test/graphql
```

Replace `my_app` with the pubspec package name. Review generated files; no runtime route or dependency is added. The illustrative operations use an example schema, not a real backend.

## Configure

Instantiate `GraphqlClient` in your composition root with the exact HTTPS GraphQL endpoint and a `TokenProvider` callback reading your current Redux/session token. Do not hardcode tokens, create a second session store, or log credentials. Dispose session-scoped BLoCs on logout/account change. A browser server must permit the app origin and needed headers via CORS, and the endpoint must not redirect. Dio uses native/web transport.

Create an `ExampleRepo(client)` and `ExampleBloc(repo)` for the screen lifetime, subscribe to its plain `data$` stream, and call `fetch(id)` or `rename(id, label)`. Replace operation documents, variables and decoders with your server schema. Variables are sent as JSON rather than interpolated into the document. Use `requiresAuth: false` only for actual deliberately public operations.

## Error and state policy

The client categorizes HTTP 401/403, other HTTP failures, network errors, cancelled requests, malformed data and HTTP-200 GraphQL errors. Partial data plus errors is deliberately rejected. Server error text is not exposed to UI; localize safe failure categories. Enforce real permission checks on your server.

A newer read cancels and supersedes the previous read; disposal cancels requests and closes the stream. The example allows one mutation at a time and ignores further reads or writes until it completes; disable competing actions in your UI. Mutations are never automatically retried. Cancellation cannot undo a committed mutation: reconcile uncertain writes by querying authoritative state or using backend-supported idempotency. The client owns no persistent session data or normalized cache. Dispose it with its owner.

The initial brick supports HTTP queries and mutations only; subscriptions, normalized caching, automatic schema code generation and offline writes are out of scope. Tests use a deterministic local HTTP adapter and illustrative schema, not a live service. Test integration against your actual backend separately.
