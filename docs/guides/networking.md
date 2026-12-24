---
seo_title: "Flutter Dio networking and typed error handling"
description: "Configure the API transport, understand the interceptor chain, handle authentication and typed AppResponse errors, and support cancellation and retry."
---

# Networking & typed errors

The generated network path keeps HTTP transport separate from parsing and rendering.

<div class="rx-flow" aria-label="Network flow"><span>Repo</span><b>→</b><span>ApiBaseHelper</span><b>→</b><span>Auth</span><b>→</b><span>Platform</span><b>→</b><span>Retry</span><b>→</b><span>Error mapping</span></div>

## Configure the API

Set `BASE_URL` in the generated app's `.env` and add feature endpoint constants in `lib/networking/api_constants.dart`. The bundled environment file is client-readable: do not include privileged API keys or signing secrets.

```dotenv
BASE_URL=https://api.example.com/v1
```

This is an example URL, not a working API. Use your backend contract.

## What the four interceptors do

| Step | Behavior in the generated code |
| --- | --- |
| Auth | Attach a bearer token only when the request scheme, host and port match the configured API |
| Platform | Inject the platform field into applicable JSON bodies |
| Retry | Two retries for transient failures on GET, HEAD, OPTIONS, PUT and DELETE, with 1s and 3s delays; excludes POST/PATCH |
| Error mapping | Convert Dio failures or a false business status into a typed `ApiException`; a 401 while a token is held dispatches logout |

Silent refresh is **not configured by default**. It is an opt-in adaptation in the harness's repository recipes. Native transport stack and certificate pinning also require deliberate application configuration; the base uses Dio's default adapter on native targets.

## Repository contract

`ApiBaseHelper` exposes GET, POST, PUT, DELETE and multipart POST/PUT, returns a raw map, and accepts a `CancelToken`. A JSON array is wrapped as `{'items': data}`. Keep model parsing out of the repository.

For a generated `profile` feature, the following method reflects the actual template's shape:

```dart
Future<Map<String, dynamic>> fetchProfile({CancelToken? cancelToken}) {
  return _api.get('/profile', cancelToken: cancelToken);
}
```

Replace the placeholder endpoint using your real API contract. The BLoC passes its token, parses the returned map, emits an `ApiResponse` and ignores request cancellation. UI consumes the response stream rather than handling raw network errors.

## Errors and safe messaging

The sealed `ApiException` hierarchy models outages, timeout, authorization failures, not-found, validation, conflicts, rate limiting, server errors, malformed data, business errors and cancellation. See [all 13 types](../architecture.md#36-networking-engine-the-13-apiexception-subtypes). Use `error.userFacingMessage(context)` to display errors rather than a raw exception string.

See [Snap Logger](../packages/snap_logger.md) for debug-only HTTP inspection, and [first feature](first-feature.md) to connect a generated repository.
