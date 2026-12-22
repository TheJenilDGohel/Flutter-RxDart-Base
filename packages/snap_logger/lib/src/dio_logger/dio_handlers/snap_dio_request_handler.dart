import 'package:dio/dio.dart';
import 'package:snap_logger/src/utlis/common_utlis.dart';
import 'package:snap_logger/src/utlis/network_titles.dart';

import '../snap_log_privacy.dart';

class SnapDioRequestHandler {
  SnapDioRequestHandler({
    required this.requestOptions,
    this.requestData = false,
    this.requestHeaders = false,
    this.showUrl = true,
    this.privacy = const SnapLogPrivacy(),
  });

  final RequestOptions requestOptions;
  final bool requestData;
  final bool requestHeaders;
  final bool showUrl;
  final SnapLogPrivacy privacy;

  String get title => NetworkTitles.httpRequest.title;
  var messageColors = "\u001b[0m\n\x1B[38;5;208m";

  String? generateTextMessage() {
    final lines = <String>['[$title] [${requestOptions.method}]'];
    if (showUrl) {
      lines.add(privacy.sanitizeUri(requestOptions.uri).toString());
    }
    if (requestData && requestOptions.data != null) {
      final body = privacy.sanitizeBody(requestOptions.data);
      lines.add('Data: ${CommonUtils.encoder.convert(body)}');
    }
    if (requestHeaders && requestOptions.headers.isNotEmpty) {
      final headers = privacy.sanitizeHeaders(requestOptions.headers);
      lines.add('Headers: ${CommonUtils.encoder.convert(headers)}');
    }
    final contents = lines.join('\n').replaceAll('\n', '$messageColors│ ');
    return '\x1B[38;5;208m┌${CommonUtils.getHorizontalLine()}'
        '$messageColors│ $contents'
        '$messageColors└${CommonUtils.getHorizontalLine()}'
        '${CommonUtils.resetColor}';
  }
}

@Deprecated('Use SnapDioRequestHandler instead')
typedef SnugDioRequestHandler = SnapDioRequestHandler;
