import 'package:dio/dio.dart';
import 'package:snap_logger/src/utlis/common_utlis.dart';
import 'package:snap_logger/src/utlis/curl_utils.dart';
import 'package:snap_logger/src/utlis/network_titles.dart';

import '../snap_log_privacy.dart';

class SnapDioResponseHandler {
  SnapDioResponseHandler({
    required this.response,
    required this.responseData,
    required this.responseHeaders,
    required this.showCurl,
    this.requestHeaders = false,
    this.requestData = false,
    this.showUrl = true,
    this.privacy = const SnapLogPrivacy(),
  });

  final Response<dynamic> response;
  final bool responseData;
  final bool responseHeaders;
  final bool showCurl;
  final bool requestHeaders;
  final bool requestData;
  final bool showUrl;
  final SnapLogPrivacy privacy;

  String get title => NetworkTitles.httpResponse.title;
  var messageColors = "\u001b[0m\n\u001b[1;92;5m";

  String generateTextMessage() {
    final lines = <String>[
      '[$title] [${response.requestOptions.method}] '
          '[Status: ${response.statusCode}]',
    ];
    if (showUrl) lines.add(privacy.sanitizeUri(response.realUri).toString());
    if (responseData && response.data != null) {
      final body = privacy.sanitizeBody(response.data);
      lines.add('Body: ${CommonUtils.encoder.convert(body)}');
    }
    if (responseHeaders && response.headers.map.isNotEmpty) {
      final headers = privacy.sanitizeHeaders(response.headers.map);
      lines.add('Response Header: ${CommonUtils.encoder.convert(headers)}');
    }
    final contents = lines.join('\n').replaceAll('\n', '$messageColors│ ');
    final message = '\u001b[1;92;5m┌${CommonUtils.getHorizontalLine()}'
        '$messageColors│ $contents'
        '$messageColors└${CommonUtils.getHorizontalLine()}'
        '${CommonUtils.resetColor}';
    if (!showCurl || !showUrl) return message;
    final curl = CurlUtils.getFormattedCurl(
      response.requestOptions,
      privacy: privacy,
      includeHeaders: requestHeaders,
      includeBody: requestData,
    );
    return '$curl\n$message';
  }
}

@Deprecated('Use SnapDioResponseHandler instead')
typedef SnugDioResponseHandler = SnapDioResponseHandler;
