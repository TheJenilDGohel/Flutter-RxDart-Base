import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger/snap_logger.dart';
import 'package:snap_logger/src/utlis/debug_print.dart' as sink;

final _fixtureStack = StackTrace.fromString(
  '#0      Fixture.log (package:fixture/app.dart:42:7)\n'
  '#1      Object.noSuchMethod (dart:core-patch/object_patch.dart:38:5)\n'
  '#2      Fixture.run (package:fixture/main.dart:12:3)',
);

void main() {
  test('snapLog emits each level, content, caller and error stack', () {
    final original = sink.debugPrintSnap;
    addTearDown(() => sink.debugPrintSnap = original);
    final messages = <String>[];
    sink.debugPrintSnap =
        (String? message, Object? color, Object? resetColor, {int? wrapWidth}) {
      expect(message, isNotNull);
      messages.add(message!);
    };

    for (final level in LogType.values) {
      snapLog('fixture-${level.name}',
          logType: level, stackTrace: _fixtureStack);
    }

    expect(messages, hasLength(LogType.values.length));
    for (var i = 0; i < LogType.values.length; i++) {
      final level = LogType.values[i];
      final name = level.name.toUpperCase();
      final output = messages[i];
      expect(output, contains('Start of $name'));
      expect(output, contains('[$name]'));
      expect(output, contains('$name Content:'));
      expect(output, contains('fixture-${level.name}'));
      expect(output, contains('package:fixture/app.dart:42:7'));
      expect(output, contains('End of $name Log'));
      if (level == LogType.error) {
        expect(output, contains('Stack Trace:'));
        expect(output, contains('Fixture.log'));
        expect(output, contains('Fixture.run'));
        expect(output, isNot(contains('No stack trace available')));
      } else {
        expect(output, isNot(contains('Stack Trace:')));
      }
    }
  });

  test('snapLog reaches the real throttled console sink', () async {
    final lines = <String>[];
    await runZoned(
      () async {
        snapLog('console-fixture',
            logType: LogType.info, stackTrace: _fixtureStack);
        await sink.debugPrintDone;
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => lines.add(line),
      ),
    );
    final output = lines.join('\n');
    expect(output, contains('Start of INFO'));
    expect(output, contains('console-fixture'));
    expect(output, contains('End of INFO Log'));
  });

  test('SnapDioLogger instantiates with defaults', () {
    final logger = SnapDioLogger();
    expect(logger.requestHeaders, isFalse);
    expect(logger.requestData, isFalse);
    expect(logger.responseHeaders, isFalse);
    expect(logger.responseData, isFalse);
    expect(logger.showCurl, isFalse);
    expect(logger.showUrl, isTrue);
    expect(logger.enabled, isTrue);
    expect(logger.enableOutsideDebug, isFalse);
  });

  test('formatForSnapLogger preserves frame locations, names and order', () {
    final formatted = StackTraceFormatter.formatForSnapLogger(
      _fixtureStack,
      useTerse: false,
    );
    final rows = formatted.split('\n');
    expect(rows, hasLength(3));
    expect(rows[0], startsWith('│  #00'));
    expect(rows[0], contains('package:fixture/app.dart 42:7'));
    expect(rows[0], endsWith('Fixture.log'));
    expect(rows[1], startsWith('│  #01'));
    expect(rows[1], contains('Object.noSuchMethod'));
    expect(rows[2], startsWith('│  #02'));
    expect(rows[2], contains('package:fixture/main.dart 12:3'));
    expect(rows[2], endsWith('Fixture.run'));
    expect(formatted, isNot(contains('No stack trace available')));
  });

  test('formatForSnapLogger marks unavailable stack traces explicitly', () {
    expect(
      StackTraceFormatter.formatForSnapLogger(StackTrace.fromString('')),
      '│  (No stack trace available)',
    );
  });
}
