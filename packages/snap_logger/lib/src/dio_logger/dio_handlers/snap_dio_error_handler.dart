import 'package:dio/dio.dart';
import 'package:snap_logger/src/utlis/common_utlis.dart';
import 'package:snap_logger/src/utlis/curl_utils.dart';
import 'package:snap_logger/src/utlis/network_titles.dart';

import '../snap_log_privacy.dart';

class SnapDioErrorHandler {
  SnapDioErrorHandler({
    required this.dioException,
    this.requestHeaders = false,
    this.requestData = false,
    this.responseHeaders = false,
    this.responseData = false,
    this.showCurl = false,
    this.showUrl = true,
    this.privacy = const SnapLogPrivacy(),
  });

  final DioException dioException;
  final bool requestHeaders;
  final bool requestData;
  final bool responseHeaders;
  final bool responseData;
  final bool showCurl;
  final bool showUrl;
  final SnapLogPrivacy privacy;

  String get title => NetworkTitles.httpError.title;
  var messageColors = "\u001b[0m\n\u001b[31m";

  String generateTextMessage() {
    final request = dioException.requestOptions;
    final response = dioException.response;
    final cancelled = dioException.type == DioExceptionType.cancel;
    final lines = <String>[
      '[${cancelled ? 'CANCELLED' : title}] [${request.method}] '
          '[Status: ${response?.statusCode}]',
      'Type: ${dioException.type.name}',
    ];
    // Arbitrary exception/status messages may contain unsanitized secrets.
    if (showUrl) {
      lines.add(
        privacy.sanitizeUri(response?.realUri ?? request.uri).toString(),
      );
    }
    if (!cancelled) {
      if (requestHeaders && request.headers.isNotEmpty) {
        final headers = privacy.sanitizeHeaders(request.headers);
        lines.add('Request Headers: ${CommonUtils.encoder.convert(headers)}');
      }
      if (requestData && request.data != null) {
        final data = privacy.sanitizeBody(request.data);
        lines.add('Request Body: ${CommonUtils.encoder.convert(data)}');
      }
      if (responseData && response?.data != null) {
        final data = privacy.sanitizeBody(response?.data);
        lines.add('Response Body: ${CommonUtils.encoder.convert(data)}');
      }
      if (responseHeaders &&
          response != null &&
          response.headers.map.isNotEmpty) {
        final headers = privacy.sanitizeHeaders(response.headers.map);
        lines.add('Response Headers: ${CommonUtils.encoder.convert(headers)}');
      }
    }
    final contents = lines.join('\n').replaceAll('\n', '$messageColors│ ');
    final message = '\u001b[31m┌${CommonUtils.getHorizontalLine()}'
        '$messageColors│ $contents'
        '$messageColors└${CommonUtils.getHorizontalLine()}'
        '${CommonUtils.resetColor}';
    if (!showCurl || !showUrl || cancelled) return message;
    final curl = CurlUtils.getFormattedCurl(
      request,
      privacy: privacy,
      includeHeaders: requestHeaders,
      includeBody: requestData,
    );
    return '$curl\n$message';
  }
}

@Deprecated('Use SnapDioErrorHandler instead')
typedef SnugDioErrorHandler = SnapDioErrorHandler;
