# Changelog

## 0.0.3 — Privacy-safe network diagnostics

- Redact sensitive headers, query parameters and structured payloads consistently on success and failure.
- Honor request/response logging flags and disable network inspection outside debug builds unless explicitly enabled.
- Generate shell-quoted, sanitized cURL templates; omit multipart files, opaque bodies and streams.
- Report cancelled requests separately without changing Dio cancellation semantics.
- Add regression tests for redaction, flag behavior, and unchanged HTTP request/response data.

## 0.0.2 — Pub.dev Polish & Assets

- Use absolute `raw.githubusercontent.com` image URLs in `README.md` so logo and wordmark render on pub.dev.
- Add `.pubignore` to exclude local build artifacts and lock files from published archives.
- Add Dartdoc comments to `SnapDioLogger` and `SnugDioLogger`.
- Rewrite the package description and README introduction around Flutter logging, Dart logging, Dio network logging, and Android logcat troubleshooting use cases.
- Add a direct link to the interactive example source and clarify the package's primary search scenarios.
- Correct the manual installation example to use the current release line.
- Add search-friendly use-case headings and an FAQ answering common Flutter logging and Dio debugging questions.
- Move installation instructions near the top of the README for faster package adoption.

## 0.0.1 — Hello, Snappy Logs!

- **First stable release** of `snap_logger` (formerly `snug_logger`).
- **Snappy, colorized console logging (`snapLog`)**: Debug, info, error, and production levels with timestamps and caller source links.
- **`SnapDioLogger` interceptor**: Formatted HTTP request, response, and error inspection for Dio.
- **Built-in cURL generator**: Copy-pasteable `curl` commands for sharing reproducible HTTP requests.
- **Android logcat truncation protection**: Paced line chunking via `debugPrint` so large JSON payloads and stack traces never get clipped.
- **Boxed stack trace formatter**: Built-in stack trace formatting without extra external dependencies.
- **Drop-in migration**: Includes `@Deprecated` `snugLog`, `SnugDioLogger`, and handler aliases.
- **Native AI Agent Skill**: Ships `skills/snap-logger-dio-logging/SKILL.md` (`skills@`).
