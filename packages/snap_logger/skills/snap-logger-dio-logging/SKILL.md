---
name: snap-logger-dio-logging
description: "Guidelines and best practices for structured app logging and Dio HTTP network inspection with SnapDioLogger and cURL generation"
---

# snap_logger — Logging & Dio Network Inspection

`snap_logger` provides formatted, color-coded console logging and an HTTP interceptor for Dio with automatic cURL command generation and Android logcat truncation protection.

## Core Capabilities

1. **Structured Console Logs (`snapLog`)**:
   - `LogType.debug` (🔎 Cyan) — Ephemeral developer diagnostics.
   - `LogType.info` (📝 Blue) — State transitions, lifecycle events, Redux actions.
   - `LogType.production` (🔬 Green) — Essential logs printed in release/production mode.
   - `LogType.error` (🚨 Red) — Errors accompanied by beautiful box-drawn (`│`) stack traces.

2. **Network Interceptor (`SnapDioLogger`)**:
   - Logs requests, responses, headers, query params, and status codes.
   - Automatically generates executable `curl` commands for quick sharing with backend engineers.
   - Protected against Android logcat's ~1000-character line truncation by using throttled line chunking.

## Setting Up `SnapDioLogger` with Dio

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_logger/snap_logger.dart';

Dio createDioClient(String baseUrl) {
  final dio = Dio(BaseOptions(baseUrl: baseUrl));

  // Only add in debug mode to prevent leaking PII in production release builds
  if (kDebugMode) {
    dio.interceptors.add(
      SnapDioLogger(
        requestHeaders: true,
        requestData: true,
        responseHeaders: false,
        responseData: true,
        showCurl: true, // Prints copy-pasteable curl commands
      ),
    );
  }

  return dio;
}
```

## Logging Application Events & Errors

```dart
import 'package:snap_logger/snap_logger.dart';

// Informational log
snapLog('User signed in: $userId', logType: LogType.info);

// Error log with stack trace
try {
  await repository.fetchData();
} catch (error, stackTrace) {
  snapLog(
    'Data fetch failed: $error',
    logType: LogType.error,
    stackTrace: stackTrace,
  );
}
```

## Good vs Bad Patterns

```dart
// ❌ BAD: Raw print() calls that are untracked and get truncated by Android logcat
print('Response data: $hugeJsonResponse');

// ✅ GOOD: Use snapLog or SnapDioLogger which throttles output to prevent logcat truncation
snapLog('Response loaded', logType: LogType.debug);

// ❌ BAD: Logging sensitive user passwords or raw auth tokens to the console
snapLog('Login attempt with password: $password', logType: LogType.debug);

// ✅ GOOD: Sanitize or omit credentials from log statements
snapLog('Login attempt for username: $username', logType: LogType.debug);
```
