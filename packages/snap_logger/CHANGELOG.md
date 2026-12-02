# Changelog

## 0.0.2 — Pub.dev Polish & Assets

- Use absolute `raw.githubusercontent.com` image URLs in `README.md` so logo and wordmark render on pub.dev.
- Add `.pubignore` to exclude local build artifacts and lock files from published archives.
- Add Dartdoc comments to `SnapDioLogger` and `SnugDioLogger`.

## 0.0.1 — Hello, Snappy Logs!

- **First stable release** of `snap_logger` (formerly `snug_logger`).
- **Snappy, colorized console logging (`snapLog`)**: Debug, info, error, and production levels with timestamps and caller source links.
- **`SnapDioLogger` interceptor**: Formatted HTTP request, response, and error inspection for Dio.
- **Built-in cURL generator**: Copy-pasteable `curl` commands for sharing reproducible HTTP requests.
- **Android logcat truncation protection**: Paced line chunking via `debugPrint` so large JSON payloads and stack traces never get clipped.
- **Boxed stack trace formatter**: Built-in stack trace formatting without extra external dependencies.
- **Drop-in migration**: Includes `@Deprecated` `snugLog`, `SnugDioLogger`, and handler aliases.
- **Native AI Agent Skill**: Ships `skills/snap-logger-dio-logging/SKILL.md` (`skills@`).
