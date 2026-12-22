import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Controls which network values may appear in diagnostics.
///
/// Redaction is applied to copies. It never alters the actual HTTP request.
/// Unknown or binary bodies are omitted rather than serialized via toString.
class SnapLogPrivacy {
  const SnapLogPrivacy({
    this.additionalSensitiveKeys = const {},
    this.maxDepth = 12,
    this.maxCollectionItems = 200,
    this.maxStringLength = 8192,
  });

  /// Extra header, query, and structured body field names to mask.
  final Set<String> additionalSensitiveKeys;

  final int maxDepth;
  final int maxCollectionItems;
  final int maxStringLength;

  static const masked = '[REDACTED]';
  static const omitted = '[OMITTED]';

  static const _sensitive = {
    'authorization',
    'proxyauthorization',
    'cookie',
    'setcookie',
    'apikey',
    'xapikey',
    'token',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'password',
    'passwd',
    'secret',
    'clientsecret',
    'privatekey',
    'session',
    'sessionid',
    'csrftoken',
    'xcsrftoken',
    'otp',
    'pin',
    'cvv',
    'cvc',
    'cardnumber',
    'signature',
    'xamzsignature',
    'xamzcredential',
    'xamzsecuritytoken',
    'sessiontoken',
    'email',
    'phone',
  };

  String _normalize(String key) =>
      key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

  bool isSensitive(String key) {
    final normalized = _normalize(key);
    return _sensitive.contains(normalized) ||
        normalized.endsWith('token') ||
        normalized.endsWith('secret') ||
        additionalSensitiveKeys.any((item) => _normalize(item) == normalized);
  }

  /// Redacts URI user info, fragment and sensitive query values.
  /// Paths may contain application-specific identifiers; use `showUrl` on the
  /// interceptor (rather than relying on key-based redaction) to omit them.
  Uri sanitizeUri(Uri uri) => uri.replace(
        userInfo: '',
        fragment: '',
        queryParameters: uri.hasQuery
            ? {
                for (final entry in uri.queryParametersAll.entries)
                  entry.key: isSensitive(entry.key)
                      ? List.filled(entry.value.length, masked)
                      : entry.value.map(_limit).toList(),
              }
            : null,
      );

  /// Produces a redacted header map without mutating its source.
  Map<String, Object?> sanitizeHeaders(Map<String, dynamic> headers) => {
        for (final entry in headers.entries)
          entry.key: isSensitive(entry.key)
              ? masked
              : _value(entry.value, 0),
      };

  /// Produces an inspectable structured body. Raw text, streams and file
  /// contents are omitted because they cannot be redacted reliably by key.
  Object? sanitizeBody(Object? body) {
    if (body is String) {
      if (body.length > maxStringLength) return omitted;
      try {
        final value = jsonDecode(body);
        if (value is Map || value is List) return _value(value, 0);
      } catch (_) {
        // Opaque content is deliberately not dumped.
      }
      return omitted;
    }
    if (body is FormData) {
      return {
        'fields': [
          for (final field in body.fields.take(maxCollectionItems))
            {
              field.key: isSensitive(field.key) ? masked : _limit(field.value),
            },
        ],
        'files': '[OMITTED: multipart file contents]',
      };
    }
    if (body is Map || body is List) return _value(body, 0);
    return body == null ? null : omitted;
  }

  String _limit(String value) => value.length > maxStringLength
      ? omitted
      : value;

  Object? _value(Object? value, int depth) {
    if (depth >= maxDepth) return omitted;
    if (value == null || value is num || value is bool) return value;
    if (value is String) return _limit(value);
    if (value is TypedData) return omitted;
    if (value is Map) {
      return {
        for (final entry in value.entries.take(maxCollectionItems))
          if (entry.key is String)
            (entry.key as String): isSensitive(entry.key as String)
                ? masked
                : _value(entry.value, depth + 1),
      };
    }
    if (value is List) {
      return [
        for (final item in value.take(maxCollectionItems))
          _value(item, depth + 1),
      ];
    }
    return omitted;
  }
}
