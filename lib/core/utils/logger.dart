// ignore_for_file: avoid_print

/// Structured logging utility for Nestly.
///
/// Provides categorized log output with emoji prefixes for quick
/// visual scanning during development. In production, logs should
/// be replaced with a proper logging service (e.g., Sentry, Firebase Crashlytics).
///
/// Usage:
/// ```dart
/// AppLogger.info('User signed in');
/// AppLogger.error('Failed to load transactions', error: e, stackTrace: st);
/// ```
class AppLogger {
  const AppLogger._();

  /// Whether logging is enabled. Set to `false` in production builds.
  static bool enabled = true;

  /// Logs an informational message.
  ///
  /// Use for general state changes and navigation events.
  static void info(String message, {String? tag}) {
    if (!enabled) return;
    print('ℹ️  [${tag ?? 'INFO'}] $message');
  }

  /// Logs a debug message.
  ///
  /// Use for detailed diagnostic information during development.
  static void debug(String message, {String? tag}) {
    if (!enabled) return;
    print('🔍 [${tag ?? 'DEBUG'}] $message');
  }

  /// Logs a warning message.
  ///
  /// Use for unexpected but recoverable situations.
  static void warning(String message, {String? tag}) {
    if (!enabled) return;
    print('⚠️  [${tag ?? 'WARN'}] $message');
  }

  /// Logs an error with optional exception and stack trace.
  ///
  /// Use for caught exceptions and error conditions.
  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!enabled) return;
    print('❌ [${tag ?? 'ERROR'}] $message');
    if (error != null) print('   Error: $error');
    if (stackTrace != null) print('   StackTrace: $stackTrace');
  }

  /// Logs a success event.
  ///
  /// Use to confirm successful operations in development.
  static void success(String message, {String? tag}) {
    if (!enabled) return;
    print('✅ [${tag ?? 'SUCCESS'}] $message');
  }
}
