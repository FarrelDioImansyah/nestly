import '../../../../shared/models/user_model.dart';

/// Immutable state class for authentication operations.
///
/// Tracks loading, success, error, and email-sent states across
/// all auth screens (login, register, forgot password).
///
/// Used by [AuthController] and watched by [LoginPage], [RegisterPage],
/// and [ForgotPasswordPage].
class AuthState {
  /// Creates an [AuthState].
  const AuthState({
    this.isLoading = false,
    this.error,
    this.user,
    this.emailSent = false,
    this.isSuccess = false,
  });

  /// Whether an async auth operation is currently in progress.
  final bool isLoading;

  /// A user-facing error message, or `null` if there is no error.
  final String? error;

  /// The currently authenticated user, or `null` if not authenticated.
  final UserModel? user;

  /// Whether a password reset email was sent successfully.
  ///
  /// Used to show a confirmation message on [ForgotPasswordPage].
  final bool emailSent;

  /// Whether the last operation completed successfully.
  final bool isSuccess;

  /// Returns `true` if there is an active error.
  bool get hasError => error != null;

  // ── Factories ─────────────────────────────────────────────────────────────

  /// Initial idle state.
  const AuthState.initial()
      : isLoading = false,
        error = null,
        user = null,
        emailSent = false,
        isSuccess = false;

  /// Loading state during an async operation.
  const AuthState.loading()
      : isLoading = true,
        error = null,
        user = null,
        emailSent = false,
        isSuccess = false;

  // ── Copy With ─────────────────────────────────────────────────────────────

  /// Returns a new [AuthState] with the given fields replaced.
  AuthState copyWith({
    bool? isLoading,
    String? Function()? error,
    UserModel? Function()? user,
    bool? emailSent,
    bool? isSuccess,
  }) =>
      AuthState(
        isLoading: isLoading ?? this.isLoading,
        error: error != null ? error() : this.error,
        user: user != null ? user() : this.user,
        emailSent: emailSent ?? this.emailSent,
        isSuccess: isSuccess ?? this.isSuccess,
      );

  /// Returns a new [AuthState] with the error cleared.
  AuthState clearError() => AuthState(
        isLoading: isLoading,
        user: user,
        emailSent: emailSent,
        isSuccess: isSuccess,
      );
}
