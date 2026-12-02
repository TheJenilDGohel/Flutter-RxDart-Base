import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger/snap_logger.dart';

void main() {
  test('snapLog formats and logs message without error', () {
    expect(() => snapLog('Testing SnapLogger', logType: LogType.debug),
        returnsNormally);
    expect(() => snapLog('Info log', logType: LogType.info), returnsNormally);
    expect(() => snapLog('Error log', logType: LogType.error), returnsNormally);
  });

  test('SnapDioLogger instantiates with defaults', () {
    final logger = SnapDioLogger();
    expect(logger.requestHeaders, isFalse);
    expect(logger.requestData, isFalse);
    expect(logger.responseHeaders, isFalse);
    expect(logger.responseData, isFalse);
    expect(logger.showCurl, isFalse);
  });

  test('formatForSnapLogger formats stack trace with box characters', () {
    final formatted =
        StackTraceFormatter.formatForSnapLogger(StackTrace.current);
    expect(formatted.contains('│'), isTrue);
  });
}
