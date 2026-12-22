<p align="center">
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/snap_logger/assets/snap_logger_logo.png" width="140" alt="snap_logger mascot" /><br/>
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/snap_logger/assets/snap_logger_wordmark.png" width="320" alt="snap_logger" />
</p>

<p align="center">
  <strong>Structured Flutter and Dart logging with Dio network inspection, cURL generation, and Android logcat truncation protection.</strong>
</p>

<p align="center">
  <a href="https://pub.dev/packages/snap_logger"><img src="https://img.shields.io/badge/version-0.0.3-2962FF.svg" alt="snap_logger 0.0.3"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-purple.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/AI%20Skills-ready-00C3FF.svg" alt="AI Agent Skills Ready">
  <img src="https://img.shields.io/badge/platform-flutter%20%7C%20dart%20%7C%20android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-blue.svg" alt="Platforms">
</p>

---

**`snap_logger`** is a structured Flutter logger, Dart logger, and Dio network interceptor for debugging mobile and cross-platform applications. It formats log levels and stack traces, inspects HTTP requests and responses, generates sanitized **cURL** templates, and protects large JSON output from **Android logcat truncation**.

If you are looking for a **Flutter logging package**, **Flutter logger**, **Dio logger**, **Dio network interceptor**, or **Flutter network logging**, `snap_logger` combines those workflows in one package.

> **Try the example:** the repository includes an interactive playground with structured logs, Dio GET/POST requests, a 404 scenario, cURL output, stack traces, and a large-payload test. [Open the example source](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/packages/snap_logger/example).

---

## Flutter logger at a glance

Use `snap_logger` when you need readable application logs and HTTP diagnostics in a Flutter or Dart project:

- **Flutter logging:** debug, info, production, and error levels with timestamps and source locations.
- **Dio network logging:** formatted requests, response bodies, headers, status codes, and failures through `SnapDioLogger`.
- **Flutter API debugging:** sanitized cURL templates help investigate failed requests in a terminal, Postman, or Bruno.
- **Android logcat logging:** large JSON responses and stack traces are emitted in safe chunks instead of being silently truncated.

The package is especially useful in BLoC, repository, authentication, checkout, and API-heavy Flutter applications where a plain `debugPrint` line is difficult to inspect.

---

## Installation

Add `snap_logger` to your Flutter or Dart project:

```bash
flutter pub add snap_logger
```

Or add the current release manually:

```yaml
dependencies:
  snap_logger: ^0.0.3
```

---

## ✨ Why Snap Logger?

- ⚡ **Snappy & Structured Console Logs**: Distinct color-coded log levels with timestamps, caller file paths, and line numbers (`debug`, `info`, `production`, `error`).
- 🌐 **Dio Network Interceptor (`SnapDioLogger`)**: Clean, formatted HTTP requests, responses, headers, query parameters, and status badges.
- 📋 **Copyable cURL Commands**: Generates sanitized `curl` templates in your terminal for immediate debugging in Postman, Bruno, or shell.
- 🛡️ **Android Logcat Truncation Protection**: Handing Android's logcat a giant payload silently truncates it at ~1000 characters. `snap_logger` uses paced line chunking via Flutter's `debugPrint` so JSON payloads and stack traces never get clipped.
- 🔍 **Clean Stack Traces**: Box-drawn (`│`) error stack traces that are clean, readable, and easy on the eyes.
- 🤖 **AI-Agent Ready**: Ships native [Package Skills](https://agentskills.io) (`skills@`) for Antigravity, Claude Code, Cursor, and GitHub Copilot.

---

## 📸 Console Output Previews

### 1. Structured Debug Log
```text
🔎 Start of DEBUG 🔎
┌──────────────────────────────────────────────────────────────────────────────────────────────────────────────
│  [DEBUG] | 18:05:39 222ms | file:///lib/features/auth/bloc/auth_bloc.dart:42:15
│  DEBUG Content: User profile loaded successfully
└──────────────────────────────────────────────────────────────────────────────────────────────────────────────
End of DEBUG Log 👋🏻
```

### 2. Formatted Error with Boxed Stack Trace
```text
🚨 Start of ERROR 🚨
┌──────────────────────────────────────────────────────────────────────────────────────────────────────────────
│  [ERROR] | 18:05:39 240ms | file:///lib/features/auth/repo/auth_repo.dart:28:9
│  ERROR Content: DioException [bad response]: 401 Unauthorized
│ ──────────────────────────────────────────────────────────────────────────────────────────────────────────────
│ │  Stack Trace: 🔍
│ │  #00 package:snap_logger/src/base_logger/snap_logger_base.dart 10:44 snapLog
│ │  #01 package:my_app/features/auth/repo/auth_repo.dart 28:9 AuthRepository.login
└──────────────────────────────────────────────────────────────────────────────────────────────────────────────
End of ERROR Log 👋🏻
```

### 3. Dio HTTP Request & Response with cURL
```text
┌──────────────────────────────────────────────────────────────────────────────────────────────────────────────
│ [cURL] (sanitized template) curl -i --globoff -X 'POST' -H 'Authorization: [REDACTED]' --data-raw '{"email":"[REDACTED]"}' -- 'https://api.example.com/v1/auth/login'
└──────────────────────────────────────────────────────────────────────────────────────────────────────────────
┌──────────────────────────────────────────────────────────────────────────────────────────────────────────────
│ [HTTP Response] [POST]  [Status: 200 OK]
│ https://api.example.com/v1/auth/login
│┌[Body]
││ {
││   "token": "[REDACTED]",
││   "user": {
││     "id": 101,
││     "name": "Alex"
││   }
││ }
└──────────────────────────────────────────────────────────────────────────────────────────────────────────────
```

---

## 🛠️ Usage

### 1. Application Logging (`snapLog`)

```dart
import 'package:snap_logger/snap_logger.dart';

// 🔎 Debug (ephemeral developer diagnostics)
snapLog('Fetching product list with filter: featured', logType: LogType.debug);

// 📝 Info (state transitions, lifecycle events, actions)
snapLog('Navigation: pushed /checkout_page', logType: LogType.info);

// 🔬 Production (visible even in release mode)
snapLog('Analytics session started', logType: LogType.production);

// 🚨 Error (clean box-drawn stack trace)
try {
  await repository.fetchOrderDetails(orderId);
} catch (error, stackTrace) {
  snapLog(
    'Failed to load order: $error',
    logType: LogType.error,
    stackTrace: stackTrace,
  );
}
```

#### Log Types Reference

| `LogType` | Icon / Color | Recommended Use | Shown in Release? |
|---|---|---|---|
| `LogType.debug` | 🔎 Cyan | Local developer diagnostics, method entries, raw payloads | ❌ No |
| `LogType.info` | 📝 Blue | High-level state transitions, screen loads, app startup | ❌ No |
| `LogType.production` | 🔬 Green | Critical operational milestones or audit telemetry | ✅ Yes |
| `LogType.error` | 🚨 Red | Exceptions, API failures, caught errors with stack traces | ✅ Yes |

---

### 2. Dio Network Logging (`SnapDioLogger`)

Add `SnapDioLogger` to your `Dio` client's interceptors list:

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_logger/snap_logger.dart';

Dio createDioClient(String baseUrl) {
  final dio = Dio(BaseOptions(baseUrl: baseUrl));

  // Only enable in debug mode to prevent leaking sensitive credentials in release builds
  if (kDebugMode) {
    dio.interceptors.add(
      SnapDioLogger(
        requestHeaders: true,
        requestData: true,
        responseHeaders: false,
        responseData: true,
        showCurl: true, // Prints a sanitized cURL template
      ),
    );
  }

  return dio;
}
```

#### `SnapDioLogger` Configuration Options

| Option | Type | Default | Description |
|---|---|---|---|
| `requestHeaders` | `bool` | `false` | Pretty-prints outgoing HTTP request headers. |
| `requestData` | `bool` | `false` | Pretty-prints outgoing HTTP request payloads / body. |
| `responseHeaders` | `bool` | `false` | Pretty-prints incoming HTTP response headers. |
| `responseData` | `bool` | `false` | Pretty-prints formatted JSON HTTP response bodies. |
| `showCurl` | `bool` | `false` | Generates a sanitized cURL template honoring request header/body flags. |
| `showUrl` | `bool` | `true` | Set false to omit URLs and cURL. |
| `enabled` | `bool` | `true` | Disables network diagnostics when false. |
| `enableOutsideDebug` | `bool` | `false` | Explicit opt-in for profile/release network logging. |
| `privacy` | `SnapLogPrivacy` | Default policy | Add app-specific sensitive key names and adjust payload limits. |
| `logPrint` | `Function(Object)` | `debugPrint` | Custom printer function (defaults to safe chunked `debugPrint`). |

---

### Privacy and cURL behavior

Network diagnostics are debug-only by default. Common secret keys are masked case-insensitively across headers, query parameters and structured bodies. Additional field names can be configured with `SnapLogPrivacy(additionalSensitiveKeys: {'customer_id'})`. This is key-based redaction, not a guarantee against all personal data: avoid logging URLs with sensitive path segments, use `showUrl: false` when needed, and keep header/body flags off unless necessary. Application `snapLog` messages must still be sanitized by the caller.

cURL output is a **sanitized POSIX-shell template**, not an exact replay. Replace placeholders locally if needed. Disabled, opaque, multipart and streaming bodies are omitted; original HTTP data is not changed. Cancellation is reported without logging the raw reason or replay command.

---

## 🔄 Migrating from `snug_logger`

`snap_logger` is the official modern successor and evolution of `snug_logger`. All existing APIs are preserved with `@Deprecated` aliases for a seamless 1-minute drop-in migration:

| Old (`snug_logger`) | New (`snap_logger`) | Status |
|---|---|---|
| `snugLog(...)` | `snapLog(...)` | Deprecated alias provided |
| `SnugDioLogger(...)` | `SnapDioLogger(...)` | Deprecated typedef provided |
| `SnugDioRequestHandler` | `SnapDioRequestHandler` | Deprecated typedef provided |
| `SnugDioResponseHandler` | `SnapDioResponseHandler` | Deprecated typedef provided |
| `SnugDioErrorHandler` | `SnapDioErrorHandler` | Deprecated typedef provided |
| `formatForSnugLogger(...)` | `formatForSnapLogger(...)` | Deprecated alias provided |

---

## 📜 Origin & Evolution

`snap_logger` is the next-generation evolution of **[`snug_logger`](https://pub.dev/packages/snug_logger)**, redesigned for the [Flutter-RxDart-Base](https://github.com/TheJenilDGohel/Flutter-RxDart-Base) ecosystem with Flutter 3.50+ compatibility, native Dart/Flutter AI agent skills (`skills@`), Android logcat truncation protection, and a modernized Dio interceptor — while keeping full backwards compatibility with existing `snug_logger` APIs.

---

## 🤖 AI Agent Skill Support

`snap_logger` ships with a built-in package skill conforming to the Dart/Flutter AI agent standard. If your team uses coding agents (Antigravity, Claude Code, Cursor, Copilot, Cline, Codex), run:

```bash
dart run skills@ get --all
```

This installs the `snap-logger-dio-logging` skill directly into your project's agent instructions folder.

---

## 📄 License

This package is licensed under the [MIT License](LICENSE). Contributions, bug reports, and pull requests are welcome on [GitHub](https://github.com/TheJenilDGohel/Flutter-RxDart-Base).

## Common Flutter logging questions

### What is the best way to log Dio requests in Flutter?

Add `SnapDioLogger` to the Dio client's interceptor list. It formats request and response details, reports failures, and can generate a sanitized cURL template with `showCurl: true`.

### How do I add a logger to a Flutter app?

Install the package and call `snapLog` from application code:

```bash
flutter pub add snap_logger
```

```dart
import 'package:snap_logger/snap_logger.dart';

snapLog('Checkout screen opened', logType: LogType.info);
```

### Does `snap_logger` prevent Android logcat truncation?

Yes. Its default printer emits large log output in paced chunks through Flutter's `debugPrint`, preventing large JSON responses and stack traces from being cut off by Android logcat limits.

### Does `snap_logger` work in release mode?

Debug and info logs are intended for development. Production and error logs remain available for release-mode operational messages. Network inspection should normally be enabled only in debug builds so credentials and response data are not exposed.

### Can I copy a failed Flutter API request into cURL?

Yes. Enable `showCurl: true` on `SnapDioLogger` to print a sanitized cURL template for the request. It honors logging flags and omits bodies that cannot safely be represented.
