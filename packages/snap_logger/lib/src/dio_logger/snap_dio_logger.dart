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

class SnapDioLogger extends Interceptor {
  final bool requestHeaders;
  final bool requestData;
  final bool responseHeaders;
  final bool responseData;
  final bool showCurl;
  void Function(Object object) logPrint;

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

@Deprecated('Use SnapDioLogger instead')
typedef SnugDioLogger = SnapDioLogger;
