import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_logger/src/dio_logger/dio_handlers/snap_dio_error_handler.dart';
import 'package:snap_logger/src/dio_logger/dio_handlers/snap_dio_request_handler.dart';

import 'dio_handlers/snap_dio_response_handler.dart';
import 'snap_log_privacy.dart';

void _safeLogPrint(Object object) => debugPrint(object.toString());

/// A Dio interceptor for privacy-aware HTTP diagnostics.
///
/// Network logging runs in debug mode by default. Enable it explicitly in
/// other build modes only when your application's logging policy permits it.
class SnapDioLogger extends Interceptor {
  final bool requestHeaders;
  final bool requestData;
  final bool responseHeaders;
  final bool responseData;
  final bool showCurl;

  /// When false, URLs and cURL output are omitted.
  final bool showUrl;

  /// Explicit opt-in to network logging in profile and release builds.
  final bool enableOutsideDebug;

  final bool enabled;
  final SnapLogPrivacy privacy;
  void Function(Object object) logPrint;

  SnapDioLogger({
    this.requestHeaders = false,
    this.requestData = false,
    this.responseHeaders = false,
    this.responseData = false,
    this.showCurl = false,
    this.showUrl = true,
    this.enableOutsideDebug = false,
    this.enabled = true,
    this.privacy = const SnapLogPrivacy(),
    this.logPrint = _safeLogPrint,
  });

  bool get _active => enabled && (kDebugMode || enableOutsideDebug);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_active) {
      try {
        final message = SnapDioRequestHandler(
          requestOptions: options,
          requestHeaders: requestHeaders,
          requestData: requestData,
          showUrl: showUrl,
          privacy: privacy,
        ).generateTextMessage();
        if (message != null) logPrint(message);
      } catch (_) {
        // Diagnostics must never prevent the actual request.
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_active) {
      try {
        final message = SnapDioErrorHandler(
          dioException: err,
          requestHeaders: requestHeaders,
          requestData: requestData,
          responseHeaders: responseHeaders,
          responseData: responseData,
          showCurl: showCurl,
          showUrl: showUrl,
          privacy: privacy,
        ).generateTextMessage();
        logPrint(message);
      } catch (_) {
        // Preserve the original Dio exception.
      }
    }
    super.onError(err, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_active) {
      try {
        final message = SnapDioResponseHandler(
          response: response,
          responseData: responseData,
          responseHeaders: responseHeaders,
          requestHeaders: requestHeaders,
          requestData: requestData,
          showCurl: showCurl,
          showUrl: showUrl,
          privacy: privacy,
        ).generateTextMessage();
        logPrint(message);
      } catch (_) {
        // Diagnostics must never change the response.
      }
    }
    super.onResponse(response, handler);
  }
}

@Deprecated('Use SnapDioLogger instead')
typedef SnugDioLogger = SnapDioLogger;
