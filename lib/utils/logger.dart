import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class AppLogger {
  AppLogger._();

  static void debug(String message, {String tag = 'AGROKSHA'}) {
    _log(LogLevel.debug, message, tag: tag);
  }

  static void info(String message, {String tag = 'AGROKSHA'}) {
    _log(LogLevel.info, message, tag: tag);
  }

  static void warning(String message, {String tag = 'AGROKSHA'}) {
    _log(LogLevel.warning, message, tag: tag);
  }

  static void error(String message, {Object? error, StackTrace? stackTrace, String tag = 'AGROKSHA'}) {
    _log(LogLevel.error, message, error: error, stackTrace: stackTrace, tag: tag);
  }

  static void _log(LogLevel level, String message, {Object? error, StackTrace? stackTrace, String tag = 'AGROKSHA'}) {
    final timestamp = DateTime.now().toIso8601String().split('T').last.substring(0, 8);
    final prefix = '[$timestamp][$tag][${level.name.toUpperCase()}]';

    if (level == LogLevel.error) {
      debugPrint('🔴 $prefix $message');
      if (error != null) debugPrint('    Error: $error');
      if (stackTrace != null) debugPrint('    StackTrace:\n$stackTrace');
    } else if (level == LogLevel.warning) {
      debugPrint('🟠 $prefix $message');
    } else if (level == LogLevel.info) {
      debugPrint('🟢 $prefix $message');
    } else {
      if (kDebugMode) {
        debugPrint('⚪ $prefix $message');
      }
    }
  }
}
