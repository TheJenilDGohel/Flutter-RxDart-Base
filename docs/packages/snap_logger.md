---
seo_title: "snap_logger: Flutter and Dart logging with Dio"
description: "Install snap_logger for structured Flutter and Dart console logs, Dio network interception, sanitized cURL templates and Android logcat-safe output."
---

# snap_logger ⚡

A snappy, beautiful, and structured console logger and Dio network interceptor for Flutter and Dart. Designed with emoji-tagged log levels, boxed caller source links, optional sanitized **cURL** template generation, and built-in **Android logcat truncation protection**.

**Current published release:** [0.0.3 on pub.dev](https://pub.dev/packages/snap_logger). The generated project currently references the workspace package via Git; standalone apps can install the published release:

```bash
flutter pub add snap_logger
```

## Features

- **Snappy Console Logging**: Distinct color-coded log levels with timestamps, caller file paths, and line numbers (`debug`, `info`, `production`, `error`).
- **SnapDioLogger Interceptor**: Clean, formatted HTTP requests, responses, headers, query parameters, and status badges.
- **cURL Generation**: Generates sanitized `curl` templates when explicitly enabled in your terminal for immediate debugging in Postman, Bruno, or shell.
- **Android Logcat Truncation Protection**: Large logs can be truncated by platform tooling. `snap_logger` uses paced line chunking via Flutter's `debugPrint` to help preserve large JSON output and stack traces.
- **Clean Stack Trace Formatting**: Beautiful box-drawn (`│`) stack traces without third-party dependencies.
- **AI Agent Skill**: Ships native `skills@` integration (`snap-logger-dio-logging`) for coding agents.

## Usage

### Simple Logging

```dart
import 'package:snap_logger/snap_logger.dart';

// Debug log
snapLog('Fetching user profile', logType: LogType.debug);

// Info log
snapLog('App initialized successfully 🚀', logType: LogType.info);

// Error log with stack trace
try {
  throw Exception('Something went wrong');
} catch (error, stackTrace) {
  snapLog('Operation failed', logType: LogType.error, stackTrace: stackTrace);
}
```

### Dio Network Logging

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_logger/snap_logger.dart';

final dio = Dio();

if (kDebugMode) {
  dio.interceptors.add(
    SnapDioLogger(
      requestHeaders: true,
      requestData: true,
      responseData: true,
      responseHeaders: false,
      showCurl: true,
    ),
  );
}
```

### Privacy-conscious HTTP inspection

`SnapDioLogger` is debug-only by default; request and response body/header inspection and cURL are opt-in. Version 0.0.3 adds privacy-aware diagnostics: sensitive keys are redacted and cURL output is a sanitized template, not a complete credential-bearing replay. Use `showUrl: false` to omit URLs and cURL; keep full body logging disabled when it isn't needed.

`enableOutsideDebug` is an explicit opt-in for other build modes. Do not enable it unless your logging policy permits it. Key-based redaction cannot identify all sensitive free-form data; review application-specific logging and omit fields or URLs that shouldn't be logged.

## Migration from `snug_logger`

`snap_logger` provides `@Deprecated` typedefs and aliases for backwards compatibility with `snug_logger`:
- `snugLog(...)` → `snapLog(...)`
- `SnugDioLogger` → `SnapDioLogger`
- `SnugDioRequestHandler` → `SnapDioRequestHandler`
- `SnugDioResponseHandler` → `SnapDioResponseHandler`
- `SnugDioErrorHandler` → `SnapDioErrorHandler`
- `formatForSnugLogger(...)` → `formatForSnapLogger(...)`

## 💖 Tribute to `snug_logger`

`snap_logger` stands on the shoulders of **[`snug_logger`](https://pub.dev/packages/snug_logger)** — originally conceived and built by **Jenil D Gohel** during his tenure at his former company, pioneering clean, emoji-tagged Flutter console logging and developer-friendly Dio HTTP inspection.

`snap_logger` represents the next chapter and independent evolution of that work: brought home into this open-source architecture ecosystem with full Flutter 3.50+ compatibility, native Dart/Flutter AI agent skills (`skills@`), Android logcat buffer truncation protection, and modernized Dio interceptor architecture — while maintaining deprecated compatibility aliases for common `snug_logger` names; review the current privacy defaults when migrating.

Heartfelt thanks to everyone who used, tested, and supported `snug_logger` along the journey! ☕
