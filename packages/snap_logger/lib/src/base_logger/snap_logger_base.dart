import 'package:snap_logger/src/base_logger/log_handler.dart';
import 'package:snap_logger/src/utlis/log_type.dart';

/// SnapLog is a logger that provides a simple and extensible API to log messages.
void snapLog(dynamic content,
    {StackTrace? stackTrace, LogType logType = LogType.debug}) {
  LogHandler.snapIt(
      content: content,
      logType: logType,
      stackTrace: stackTrace ?? StackTrace.current);
}

/// Backward compatibility alias for [snapLog].
@Deprecated('Use snapLog instead')
void snugLog(dynamic content,
        {StackTrace? stackTrace, LogType logType = LogType.debug}) =>
    snapLog(content, stackTrace: stackTrace, logType: logType);
