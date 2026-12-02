import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_logger/src/dio_logger/dio_handlers/snap_dio_error_handler.dart';
import 'package:snap_logger/src/dio_logger/dio_handlers/snap_dio_request_handler.dart';

import 'dio_handlers/snap_dio_response_handler.dart';

/// Handing Android's `print()` one giant formatted log block in a single
/// call truncates it at roughly 1000 characters, and even printing it line
/// by line without pacing can still overflow the OS log buffer (observed:
/// devices with heavy background logging and a small logcat ring buffer
/// silently drop lines once a burst of prints outruns what logcat retains).
/// [debugPrint] avoids both: it splits on newlines and throttles output to
/// stay under what the platform log buffer can hold.
void _safeLogPrint(Object object) => debugPrint(object.toString());

/// A Dio [Interceptor] that logs formatted HTTP requests, responses, errors,
/// and optional cURL commands using [debugPrint] to avoid Android logcat truncation.
class SnapDioLogger extends Interceptor {
  /// Whether to log HTTP request headers.
  final bool requestHeaders;

  /// Whether to log HTTP request body data.
  final bool requestData;

  /// Whether to log HTTP response headers.
  final bool responseHeaders;

  /// Whether to log HTTP response body data.
  final bool responseData;

  /// Whether to print an equivalent `curl` command for each request/response.
  final bool showCurl;

  /// Callback used to output formatted log lines (defaults to [debugPrint]).
  void Function(Object object) logPrint;

  /// Creates a [SnapDioLogger] interceptor.
  SnapDioLogger(
      {this.requestHeaders = false,
      this.requestData = false,
      this.responseHeaders = false,
      this.responseData = false,
      this.showCurl = false,
      this.logPrint = _safeLogPrint});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      final httpLog = SnapDioRequestHandler(
          requestOptions: options,
          requestHeaders: requestHeaders,
          requestData: requestData);
      if (httpLog.generateTextMessage() != null) {
        logPrint(httpLog.generateTextMessage() ?? "");
      }
    } catch (_) {}
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    super.onError(err, handler);
    try {
      final httpErrorLog = SnapDioErrorHandler(
        dioException: err,
      );
      logPrint(httpErrorLog.generateTextMessage());
    } catch (_) {}
  }

  @override
  void onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    try {
      final httpLog = SnapDioResponseHandler(
        response: response,
        responseData: responseData,
        responseHeaders: responseHeaders,
        showCurl: showCurl,
      );
      logPrint(httpLog.generateTextMessage());
    } catch (_) {}
    super.onResponse(response, handler);
  }
}

/// Backward compatibility alias for [SnapDioLogger].
@Deprecated('Use SnapDioLogger instead')
typedef SnugDioLogger = SnapDioLogger;
