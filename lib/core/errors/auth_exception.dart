import 'app_exception.dart';

/// Exception thrown when an authentication operation fails.
///
/// Covers sign-in failures, sign-up errors, session expiry,
/// and unauthorized access attempts.
class AuthException extends AppException {
  /// Creates an [AuthException].
  const AuthException({
    required super.message,
    super.code,
    super.stackTrace,
  });

  // ── Factory Constructors ──────────────────────────────────────────────────

  /// The user provided invalid credentials (wrong email or password).
  factory AuthException.invalidCredentials() => const AuthException(
        message: 'Invalid email or password. Please try again.',
        code: 'AUTH_INVALID_CREDENTIALS',
      );

  /// The user's account has not been confirmed via email.
  factory AuthException.emailNotConfirmed() => const AuthException(
        message: 'Please confirm your email address before signing in.',
        code: 'AUTH_EMAIL_NOT_CONFIRMED',
      );

  /// The user attempted an action that requires authentication.
  factory AuthException.unauthenticated() => const AuthException(
        message: 'You must be signed in to perform this action.',
        code: 'AUTH_UNAUTHENTICATED',
      );

  /// The user's session has expired.
  factory AuthException.sessionExpired() => const AuthException(
        message: 'Your session has expired. Please sign in again.',
        code: 'AUTH_SESSION_EXPIRED',
      );

  /// An email address is already registered.
  factory AuthException.emailAlreadyInUse() => const AuthException(
        message: 'An account with this email already exists.',
        code: 'AUTH_EMAIL_IN_USE',
      );
}
