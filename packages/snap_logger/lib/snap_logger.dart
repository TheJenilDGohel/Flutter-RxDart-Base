/// A snappy, crisp, and efficient logging package for Flutter applications.
///
/// Snap Logger provides:
/// - Colorful, emoji-filled log messages with structured formatting
/// - Multiple log levels: debug, info, error, and production
/// - Beautiful stack trace formatting that matches the log aesthetic
/// - Network request logging with [SnapDioLogger]
/// - Safe Android log output via throttled print to prevent buffer truncation
/// - Zero external dependencies for stack trace functionality
///
/// Example:
/// ```dart
/// import 'package:snap_logger/snap_logger.dart';
///
/// snapLog('Hello, Snap Logger! ⚡', logType: LogType.info);
///
/// try {
///   throw Exception('Error!');
/// } catch (error, stackTrace) {
///   snapLog('Error occurred', logType: LogType.error, stackTrace: stackTrace);
/// }
/// ```
library;

export 'src/base_logger/snap_logger_base.dart';
export 'src/dio_logger/snap_dio_logger.dart';
export 'src/dio_logger/snap_log_privacy.dart';
export 'src/utlis/log_type.dart';
export 'src/utlis/stack_trace_formatter.dart';
