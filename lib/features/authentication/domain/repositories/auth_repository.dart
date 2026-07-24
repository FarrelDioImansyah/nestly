import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../../../authentication/domain/entities/register_params.dart';

/// Abstract repository interface defining the authentication contract.
///
/// The domain layer depends on this abstraction.
/// The data layer provides the concrete [AuthRepositoryImpl].
///
/// All methods return [Result<T, Exception>] to make error handling explicit.
abstract class AuthRepository {
  // ── Auth Operations ───────────────────────────────────────────────────────

  /// Signs in an existing user with [email] and [password].
  ///
  /// Returns the authenticated [UserModel] on success.
  Future<Result<UserModel, Exception>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Registers a new user and initializes their workspace + categories.
  ///
  /// Creates:
  /// 1. Supabase Auth account
  /// 2. User profile in `profiles` table
  /// 3. Personal workspace in `workspaces` table
  /// 4. Workspace membership with `owner` role
  /// 5. Default categories for the workspace
  ///
  /// Returns the newly created [UserModel] on success.
  Future<Result<UserModel, Exception>> signUpWithEmail(RegisterParams params);

  /// Signs out the currently authenticated user.
  Future<Result<void, Exception>> signOut();

  /// Sends a password reset email to [email].
  Future<Result<void, Exception>> sendPasswordResetEmail(String email);

  /// Returns the currently authenticated [UserModel], or `null` if signed out.
  ///
  /// This is a synchronous check of the active session.
  UserModel? getCurrentUser();

  // ── Auth State Stream ─────────────────────────────────────────────────────

  /// A stream emitting the current [UserModel] whenever auth state changes.
  ///
  /// Emits `null` when the user is signed out.
  Stream<UserModel?> get authStateChanges;

  // ── Google Sign In (Architecture Prepared — Not Implemented) ─────────────

  /// Signs in with a Google account.
  ///
  /// **Architecture prepared — implementation pending Google Sign-In setup.**
  Future<Result<UserModel, Exception>> signInWithGoogle();
}
