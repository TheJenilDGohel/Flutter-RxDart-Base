# snap_logger ⚡

A snappy, beautiful, and structured console logger and Dio network interceptor for Flutter and Dart. Designed with emoji-tagged log levels, boxed caller source links, instant copy-pasteable **cURL** command generation, and built-in **Android logcat truncation protection**.

## Features

- **Snappy Console Logging**: Distinct color-coded log levels with timestamps, caller file paths, and line numbers (`debug`, `info`, `production`, `error`).
- **SnapDioLogger Interceptor**: Clean, formatted HTTP requests, responses, headers, query parameters, and status badges.
- **cURL Generation**: Automatically generates reproducible `curl` commands in your terminal for immediate debugging in Postman, Bruno, or shell.
- **Android Logcat Truncation Protection**: Handing Android's logcat a giant payload silently truncates it at ~1000 characters. `snap_logger` uses paced line chunking via Flutter's `debugPrint` so JSON payloads and stack traces never get clipped.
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

`snap_logger` represents the next chapter and independent evolution of that work: brought home into this open-source architecture ecosystem with full Flutter 3.50+ compatibility, native Dart/Flutter AI agent skills (`skills@`), Android logcat buffer truncation protection, and modernized Dio interceptor architecture — while maintaining complete backwards compatibility with every line of code written for `snug_logger`.

Heartfelt thanks to everyone who used, tested, and supported `snug_logger` along the journey! ☕
