/// Base class for all application-level exceptions in Nestly.
///
/// All feature-specific exceptions should extend [AppException] to ensure
/// consistent error handling across the application.
///
/// Usage:
/// ```dart
/// throw AppException(message: 'Something went wrong', code: 'ERR_001');
/// ```
class AppException implements Exception {
  /// Creates an [AppException] with the given [message] and optional [code].
  const AppException({
    required this.message,
    this.code,
    this.stackTrace,
  });

  /// A human-readable description of the error.
  final String message;

  /// An optional machine-readable error code (e.g., 'AUTH_INVALID_CREDENTIALS').
  final String? code;

  /// The original stack trace, if captured.
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}
