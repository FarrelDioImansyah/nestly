import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/logger.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';
import 'auth_state.dart';

part 'auth_controller.g.dart';

/// The central Riverpod notifier for authentication operations.
///
/// Manages [AuthState] across all auth screens and coordinates:
/// - Sign in with email/password
/// - Register with email/password (incl. workspace + category initialization)
/// - Sign out
/// - Send password reset email
///
/// Navigation is NOT triggered from here — it happens reactively
/// in [AppRouter] via [authStateProvider].
@riverpod
class AuthController extends _$AuthController {
  @override
  AuthState build() => const AuthState.initial();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  // ── Sign In ───────────────────────────────────────────────────────────────

  /// Signs in the user with [email] and [password].
  ///
  /// Updates state to loading, then to success (user set) or error.
  /// On success, [authStateProvider] emits `true` and [AppRouter] redirects.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    final result = await _repo.signInWithEmail(
      email: email,
      password: password,
    );

    result.when(
      success: (UserModel user) {
        AppLogger.success('AuthController: sign in success', tag: 'AUTH_CTRL');
        state = AuthState(user: user, isSuccess: true);
      },
      failure: (Exception error) {
        AppLogger.error('AuthController: sign in failed',
            error: error, tag: 'AUTH_CTRL');
        state = AuthState(error: error.toString().replaceFirst('Exception: ', ''));
      },
    );
  }

  // ── Register ──────────────────────────────────────────────────────────────

  /// Registers a new user with the given [params].
  ///
  /// After successful registration, the router navigates to dashboard
  /// automatically via [authStateProvider].
  Future<void> register(RegisterParams params) async {
    state = const AuthState.loading();

    final result = await _repo.signUpWithEmail(params);

    result.when(
      success: (UserModel user) {
        AppLogger.success('AuthController: registration success', tag: 'AUTH_CTRL');
        state = AuthState(user: user, isSuccess: true);
      },
      failure: (Exception error) {
        AppLogger.error('AuthController: registration failed',
            error: error, tag: 'AUTH_CTRL');
        state = AuthState(
            error: error.toString().replaceFirst('Exception: ', ''));
      },
    );
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────

  /// Signs out the current user.
  ///
  /// On success, [authStateProvider] emits `false` and [AppRouter] redirects to login.
  Future<void> signOut() async {
    state = const AuthState.loading();

    final result = await _repo.signOut();

    result.when(
      success: (_) {
        AppLogger.success('AuthController: signed out', tag: 'AUTH_CTRL');
        state = const AuthState.initial();
      },
      failure: (Exception error) {
        AppLogger.error('AuthController: sign out failed',
            error: error, tag: 'AUTH_CTRL');
        // Even on failure, clear local state
        state = const AuthState.initial();
      },
    );
  }

  // ── Reset Password ────────────────────────────────────────────────────────

  /// Sends a password reset email to [email].
  ///
  /// On success, sets [AuthState.emailSent] to `true` so the UI
  /// can display a confirmation message.
  Future<void> sendPasswordReset(String email) async {
    state = const AuthState.loading();

    final result = await _repo.sendPasswordResetEmail(email);

    result.when(
      success: (_) {
        AppLogger.success('AuthController: reset email sent', tag: 'AUTH_CTRL');
        state = const AuthState(emailSent: true, isSuccess: true);
      },
      failure: (Exception error) {
        AppLogger.error('AuthController: reset email failed',
            error: error, tag: 'AUTH_CTRL');
        state = AuthState(
            error: error.toString().replaceFirst('Exception: ', ''));
      },
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Clears the current error from state.
  ///
  /// Call this when the user starts typing after an error to dismiss
  /// the error banner.
  void clearError() {
    if (state.hasError) {
      state = state.clearError();
    }
  }
}
