import 'package:flutter/foundation.dart';

/// Simple logger utility for production-safe logging
class Logger {
  static const String _prefix = '🔷 StudySpace';

  /// Log info message
  static void info(String message) {
    if (kDebugMode) {
      debugPrint('$_prefix ℹ️ $message');
    }
  }

  /// Log success message
  static void success(String message) {
    if (kDebugMode) {
      debugPrint('$_prefix ✅ $message');
    }
  }

  /// Log warning message
  static void warning(String message) {
    if (kDebugMode) {
      debugPrint('$_prefix ⚠️ $message');
    }
  }

  /// Log error message
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('$_prefix ❌ $message');
      if (error != null) debugPrint('Error: $error');
      if (stackTrace != null) debugPrint('Stack: $stackTrace');
    }
  }

  /// Log debug message
  static void debug(String message) {
    if (kDebugMode) {
      debugPrint('$_prefix 🐛 $message');
    }
  }
}
