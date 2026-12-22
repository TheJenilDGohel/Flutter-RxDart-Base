import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:snap_logger/src/utlis/common_utlis.dart';
import 'package:snap_logger/src/utlis/network_titles.dart';

import '../dio_logger/snap_log_privacy.dart';

class CurlUtils {
  // POSIX shell quoting. Single quotes inside the value are escaped by
  // closing the quoted string, inserting a quoted apostrophe, then reopening.
  static String _quote(String value) => "'${value.replaceAll("'", "'\"'\"'")}'";

  /// Returns a sanitized POSIX-shell template, not a credential-bearing replay.
  static String generateCurl(
    RequestOptions options, {
    SnapLogPrivacy privacy = const SnapLogPrivacy(),
    bool includeHeaders = false,
    bool includeBody = false,
  }) {
    final components = <String>[
      'curl -i --globoff',
      '-X ${_quote(options.method)}',
    ];
    if (includeHeaders) {
      final headers = privacy.sanitizeHeaders(options.headers);
      for (final entry in headers.entries) {
        final key = entry.key.toLowerCase();
        // Sanitized bodies cannot preserve the original length or boundary.
        if (key == 'content-length' ||
            key == 'transfer-encoding' ||
            key == 'host' ||
            key == 'content-type') {
          continue;
        }
        // Never include HTTP header injection or terminal control characters.
        if (entry.key.contains(RegExp(r'[\r\n]'))) continue;
        final value = entry.value;
        final values = value is List ? value : [value];
        for (final item in values) {
          if (item == null) continue;
          final header = item.toString();
          if (header.contains(RegExp(r'[\r\n]'))) continue;
          components.add('-H ${_quote('${entry.key}: $header')}');
        }
      }
    }
    var omittedBody = options.data != null;
    if (includeBody && options.data != null && options.data is! FormData) {
      final safeBody = privacy.sanitizeBody(options.data);
      final contentType = options.contentType?.toLowerCase() ?? '';
      if (safeBody is Map &&
          contentType.startsWith(Headers.formUrlEncodedContentType)) {
        // Only scalar values are safely reconstructable without guessing Dio's
        // collection/list-format encoding semantics.
        if (safeBody.values.every(
          (value) =>
              value == null || value is num || value is bool || value is String,
        )) {
          components.add(
            '-H ${_quote('Content-Type: application/x-www-form-urlencoded')}',
          );
          for (final entry in safeBody.entries) {
            components.add(
              '--data-urlencode ${_quote('${entry.key}=${entry.value ?? ''}')}',
            );
          }
          omittedBody = false;
        }
      } else if ((safeBody is Map || safeBody is List) &&
          (contentType.isEmpty || contentType.contains('json'))) {
        components.add('-H ${_quote('Content-Type: application/json')}');
        components.add('--data-raw ${_quote(jsonEncode(safeBody))}');
        omittedBody = false;
      }
    }
    components.add('-- ${_quote(privacy.sanitizeUri(options.uri).toString())}');
    final command = components.join(' ');
    return omittedBody ? '$command # body omitted' : command;
  }

  static String getFormattedCurl(
    RequestOptions options, {
    SnapLogPrivacy privacy = const SnapLogPrivacy(),
    bool includeHeaders = false,
    bool includeBody = false,
  }) {
    const colorCode = "\x1B[38;2;0;195;255m";
    final command = generateCurl(
      options,
      privacy: privacy,
      includeHeaders: includeHeaders,
      includeBody: includeBody,
    );
    return '$colorCode┌${CommonUtils.getHorizontalLine()}\n'
        '│ [${NetworkTitles.httpRequestCurl.title}] (sanitized template) '
        '$command\n'
        '$colorCode└${CommonUtils.getHorizontalLine()}'
        '${CommonUtils.resetColor}';
  }
}
