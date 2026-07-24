import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../core/errors/auth_exception.dart' as app_auth;
import '../../../../core/utils/logger.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/entities/register_params.dart';

/// Remote data source for all Supabase authentication operations.
///
/// This class is the only place that interacts directly with Supabase Auth,
/// the database tables (profiles, workspaces, workspace_members, categories),
/// and the storage bucket for avatars.
///
/// Error mapping (Supabase exceptions → AppException) is handled by
/// [AuthRepositoryImpl], not here. This class throws raw exceptions.
class AuthRemoteDataSource {
  /// Creates an [AuthRemoteDataSource] with the given Supabase [_client].
  const AuthRemoteDataSource(this._client);

  final SupabaseClient _client;
  final _uuid = const Uuid();

  // ── Auth Operations ───────────────────────────────────────────────────────

  /// Signs in a user with [email] and [password].
  ///
  /// Returns a [UserModel] built from the authenticated session.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final User? user = response.user;
    if (user == null) {
      throw const app_auth.AuthException(
        message: 'Sign in failed. Please try again.',
        code: 'AUTH_SIGN_IN_FAILED',
      );
    }

    AppLogger.success('User signed in: ${user.id}', tag: 'AUTH_DS');
    return _buildUserModel(user);
  }

  /// Registers a new user and initializes their complete workspace.
  ///
  /// **Initialization sequence:**
  /// 1. Create Supabase Auth account
  /// 2. Insert profile into `profiles` table
  /// 3. Create personal workspace in `workspaces` table
  /// 4. Add user to `workspace_members` as `owner`
  /// 5. Insert default categories for the workspace
  Future<UserModel> signUpWithEmail(RegisterParams params) async {
    // Step 1: Create Supabase Auth account
    final AuthResponse response = await _client.auth.signUp(
      email: params.email,
      password: params.password,
      data: {'full_name': params.fullName},
    );

    final User? user = response.user;
    if (user == null) {
      throw const app_auth.AuthException(
        message: 'Registration failed. Please try again.',
        code: 'AUTH_SIGN_UP_FAILED',
      );
    }

    AppLogger.info('Auth account created: ${user.id}', tag: 'AUTH_DS');

    // Steps 2–5: Initialize all database objects for the new user.
    await _initializeUserData(user: user, fullName: params.fullName);

    AppLogger.success('User registration complete: ${user.id}', tag: 'AUTH_DS');
    return _buildUserModel(user, displayName: params.fullName);
  }

  /// Signs out the currently authenticated user.
  Future<void> signOut() async {
    await _client.auth.signOut();
    AppLogger.info('User signed out', tag: 'AUTH_DS');
  }

  /// Sends a password reset email to [email].
  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email);
    AppLogger.info('Password reset email sent to $email', tag: 'AUTH_DS');
  }

  /// Returns the current Supabase [User], or `null` if not authenticated.
  User? get currentSupabaseUser => _client.auth.currentUser;

  /// A stream of [AuthState] changes from Supabase.
  Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  // ── Google Sign In (Architecture Prepared) ────────────────────────────────

  /// Signs in with Google OAuth.
  ///
  /// **Not yet implemented — architecture prepared.**
  Future<UserModel> signInWithGoogle() {
    throw UnimplementedError(
      'Google Sign In — implement when Google OAuth is configured in Supabase.',
    );
  }

  // ── Private Helpers ───────────────────────────────────────────────────────

  /// Initializes all database objects for a newly registered user.
  ///
  /// Runs sequentially to ensure referential integrity:
  /// profile → workspace → member → categories.
  Future<void> _initializeUserData({
    required User user,
    required String fullName,
  }) async {
    try {
      final String workspaceId = _uuid.v4();
      final String now = DateTime.now().toUtc().toIso8601String();

      // Step 2: Create profile
      await _client.from(AppConstants.tableProfiles).upsert({
        'id': user.id,
        'email': user.email,
        'display_name': fullName,
        'avatar_url': null,
        'created_at': now,
        'updated_at': now,
      });
      AppLogger.debug('Profile created', tag: 'AUTH_DS');

      // Step 3: Create personal workspace
      await _client.from(AppConstants.tableWorkspaces).insert({
        'id': workspaceId,
        'name': '$fullName\'s Finance',
        'type': 'personal',
        'owner_id': user.id,
        'created_at': now,
        'updated_at': now,
      });
      AppLogger.debug('Workspace created: $workspaceId', tag: 'AUTH_DS');

      // Step 4: Add user as workspace owner
      await _client.from(AppConstants.tableWorkspaceMembers).insert({
        'workspace_id': workspaceId,
        'user_id': user.id,
        'role': 'owner',
        'joined_at': now,
      });
      AppLogger.debug('Workspace membership created', tag: 'AUTH_DS');

      // Step 5: Insert default categories
      await _insertDefaultCategories(
        workspaceId: workspaceId,
        now: now,
      );
      AppLogger.debug('Default categories created', tag: 'AUTH_DS');
    } catch (e, st) {
      AppLogger.error(
        'Failed to initialize user data for ${user.id}',
        tag: 'AUTH_DS',
        error: e,
        stackTrace: st,
      );
      // We do NOT rethrow here — the user account was created successfully.
      // Initialization failures can be retried or handled via a repair flow.
      // This prevents forcing the user to re-register.
    }
  }

  /// Inserts the 8 default expense/income categories for a new workspace.
  Future<void> _insertDefaultCategories({
    required String workspaceId,
    required String now,
  }) async {
    final List<Map<String, dynamic>> categories = [
      // ── Expense Categories ──────────────────────────────────────────────
      _category(
        workspaceId: workspaceId,
        name: 'Food & Dining',
        type: 'expense',
        icon: 'restaurant',
        color: '#F59E0B',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Transportation',
        type: 'expense',
        icon: 'directions_car',
        color: '#3B82F6',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Shopping',
        type: 'expense',
        icon: 'shopping_bag',
        color: '#EC4899',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Entertainment',
        type: 'expense',
        icon: 'movie',
        color: '#8B5CF6',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Health',
        type: 'expense',
        icon: 'favorite',
        color: '#EF4444',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Education',
        type: 'expense',
        icon: 'school',
        color: '#06B6D4',
        now: now,
      ),
      // ── Income Categories ───────────────────────────────────────────────
      _category(
        workspaceId: workspaceId,
        name: 'Salary',
        type: 'income',
        icon: 'account_balance_wallet',
        color: '#10B981',
        now: now,
      ),
      _category(
        workspaceId: workspaceId,
        name: 'Other',
        type: 'both',
        icon: 'category',
        color: '#6B7280',
        now: now,
      ),
    ];

    await _client.from(AppConstants.tableCategories).insert(categories);
  }

  /// Builds a category map for database insertion.
  Map<String, dynamic> _category({
    required String workspaceId,
    required String name,
    required String type,
    required String icon,
    required String color,
    required String now,
  }) =>
      {
        'id': _uuid.v4(),
        'workspace_id': workspaceId,
        'name': name,
        'type': type,
        'icon': icon,
        'color': color,
        'is_default': true,
        'created_at': now,
      };

  /// Constructs a [UserModel] from a Supabase [User].
  UserModel _buildUserModel(User user, {String? displayName}) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      displayName: displayName ?? user.userMetadata?['full_name'] as String?,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      createdAt: DateTime.parse(user.createdAt),
      updatedAt: DateTime.now(),
    );
  }
}
