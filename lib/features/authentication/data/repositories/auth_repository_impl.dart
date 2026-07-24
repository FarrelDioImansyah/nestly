import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/auth_exception.dart' as app_exceptions;
import '../../../../core/errors/network_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Concrete implementation of [AuthRepository].
///
/// Delegates all Supabase operations to [AuthRemoteDataSource].
/// Maps raw Supabase/network exceptions to typed [AppException] variants
/// so the domain and presentation layers never see Supabase-specific errors.
class AuthRepositoryImpl implements AuthRepository {
  /// Creates an [AuthRepositoryImpl] with the given [_dataSource].
  const AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  // ── Sign In ───────────────────────────────────────────────────────────────

  @override
  Future<Result<UserModel, Exception>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserModel user = await _dataSource.signInWithEmail(
        email: email,
        password: password,
      );
      return Result.success(user);
    } on AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e, st) {
      AppLogger.error('signInWithEmail failed',
          error: e, stackTrace: st, tag: 'AUTH_REPO');
      return Result.failure(_mapGenericError(e));
    }
  }

  // ── Sign Up ───────────────────────────────────────────────────────────────

  @override
  Future<Result<UserModel, Exception>> signUpWithEmail(
      RegisterParams params) async {
    try {
      final UserModel user = await _dataSource.signUpWithEmail(params);
      return Result.success(user);
    } on AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e, st) {
      AppLogger.error('signUpWithEmail failed',
          error: e, stackTrace: st, tag: 'AUTH_REPO');
      return Result.failure(_mapGenericError(e));
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────

  @override
  Future<Result<void, Exception>> signOut() async {
    try {
      await _dataSource.signOut();
      return const Result.success(null);
    } catch (e, st) {
      AppLogger.error('signOut failed',
          error: e, stackTrace: st, tag: 'AUTH_REPO');
      return Result.failure(_mapGenericError(e));
    }
  }

  // ── Password Reset ────────────────────────────────────────────────────────

  @override
  Future<Result<void, Exception>> sendPasswordResetEmail(String email) async {
    try {
      await _dataSource.sendPasswordResetEmail(email);
      return const Result.success(null);
    } on AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e, st) {
      AppLogger.error('sendPasswordResetEmail failed',
          error: e, stackTrace: st, tag: 'AUTH_REPO');
      return Result.failure(_mapGenericError(e));
    }
  }

  // ── Current User ──────────────────────────────────────────────────────────

  @override
  UserModel? getCurrentUser() {
    final user = _dataSource.currentSupabaseUser;
    if (user == null) return null;
    return _supabaseUserToModel(user);
  }

  // ── Auth State Stream ─────────────────────────────────────────────────────

  @override
  Stream<UserModel?> get authStateChanges =>
      _dataSource.authStateChanges.map((event) {
        final user = event.session?.user;
        if (user == null) return null;
        return _supabaseUserToModel(user);
      });

  // ── Google Sign In ────────────────────────────────────────────────────────

  @override
  Future<Result<UserModel, Exception>> signInWithGoogle() async {
    try {
      final UserModel user = await _dataSource.signInWithGoogle();
      return Result.success(user);
    } catch (_) {
      return const Result.failure(
        app_exceptions.AuthException(
          message: 'Google Sign In is not yet available.',
          code: 'AUTH_GOOGLE_NOT_IMPLEMENTED',
        ),
      );
    }
  }

  // ── Private Helpers ───────────────────────────────────────────────────────

  UserModel _supabaseUserToModel(User user) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['full_name'] as String?,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      createdAt: DateTime.parse(user.createdAt),
      updatedAt: DateTime.now(),
    );
  }

  /// Maps a Supabase [AuthException] to an [app_exceptions.AuthException].
  Exception _mapSupabaseAuthError(AuthException e) {
    AppLogger.warning('Supabase auth error: ${e.message}', tag: 'AUTH_REPO');
    final String msg = e.message.toLowerCase();

    if (msg.contains('invalid login credentials') ||
        msg.contains('wrong password') ||
        msg.contains('invalid password')) {
      return app_exceptions.AuthException.invalidCredentials();
    }
    if (msg.contains('user already registered') ||
        msg.contains('email already exists') ||
        msg.contains('already been registered')) {
      return app_exceptions.AuthException.emailAlreadyInUse();
    }
    if (msg.contains('email not confirmed') ||
        msg.contains('email address not confirmed')) {
      return app_exceptions.AuthException.emailNotConfirmed();
    }
    if (msg.contains('session not found') ||
        msg.contains('session expired') ||
        msg.contains('jwt expired')) {
      return app_exceptions.AuthException.sessionExpired();
    }

    return app_exceptions.AuthException(
      message: e.message,
      code: 'AUTH_SUPABASE_ERROR',
    );
  }

  /// Maps a generic exception to a [NetworkException].
  Exception _mapGenericError(Object e) {
    final String msg = e.toString().toLowerCase();
    if (msg.contains('socket') ||
        msg.contains('connection') ||
        msg.contains('network') ||
        msg.contains('unreachable')) {
      return NetworkException.noConnection();
    }
    if (msg.contains('timeout')) {
      return NetworkException.timeout();
    }
    return NetworkException.serverError(e.toString());
  }
}
