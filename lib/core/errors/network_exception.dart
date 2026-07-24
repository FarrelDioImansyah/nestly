import 'app_exception.dart';

/// Exception thrown when a network or Supabase database operation fails.
///
/// Covers connection timeouts, server errors, and PostgREST API failures.
class NetworkException extends AppException {
  /// Creates a [NetworkException].
  const NetworkException({
    required super.message,
    super.code,
    super.stackTrace,
  });

  // ── Factory Constructors ──────────────────────────────────────────────────

  /// No internet connection is available.
  factory NetworkException.noConnection() => const NetworkException(
        message: 'No internet connection. Please check your network.',
        code: 'NET_NO_CONNECTION',
      );

  /// The request timed out before a response was received.
  factory NetworkException.timeout() => const NetworkException(
        message: 'The request timed out. Please try again.',
        code: 'NET_TIMEOUT',
      );

  /// The server returned an unexpected error response.
  factory NetworkException.serverError([String? detail]) => NetworkException(
        message: detail ?? 'An unexpected server error occurred.',
        code: 'NET_SERVER_ERROR',
      );

  /// A database operation (PostgREST) failed.
  factory NetworkException.databaseError([String? detail]) => NetworkException(
        message: detail ?? 'A database error occurred. Please try again.',
        code: 'NET_DATABASE_ERROR',
      );
}
