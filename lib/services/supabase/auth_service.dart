import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

part 'auth_service.g.dart';

/// Provides authentication operations backed by Supabase Auth.
///
/// This service acts as the single interface for all auth interactions.
/// Feature providers depend on this service rather than the raw Supabase client.
///
/// **Scaffolded — implementation in future phase.**
///
/// Methods are stubbed with `UnimplementedError` to clearly mark what
/// needs to be built, while allowing the app to compile and route correctly.
class AuthService {
  /// Creates an [AuthService] with the given [_supabaseService].
  const AuthService(this._supabaseService);

  final SupabaseService _supabaseService;

  /// Signs in an existing user with [email] and [password].
  ///
  /// Returns an [AuthResponse] on success, or throws on failure.
  ///
  /// **Not yet implemented.**
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    throw UnimplementedError('signInWithEmail — implement in auth feature');
  }

  /// Registers a new user with [email] and [password].
  ///
  /// Returns an [AuthResponse] on success, or throws on failure.
  ///
  /// **Not yet implemented.**
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) {
    throw UnimplementedError('signUpWithEmail — implement in auth feature');
  }

  /// Signs out the currently authenticated user.
  ///
  /// **Not yet implemented.**
  Future<void> signOut() {
    throw UnimplementedError('signOut — implement in auth feature');
  }

  /// Returns the currently authenticated [User], or `null` if not signed in.
  User? getCurrentUser() {
    return _supabaseService.auth.currentUser;
  }

  /// A stream of [AuthState] changes.
  ///
  /// Emits an event whenever the auth state changes (sign-in, sign-out,
  /// token refresh, etc.).
  Stream<AuthState> get authStateChanges =>
      _supabaseService.auth.onAuthStateChange;
}

/// Provides the singleton [AuthService] instance.
@riverpod
AuthService authService(Ref ref) {
  final SupabaseService supabase = ref.watch(supabaseServiceProvider);
  return AuthService(supabase);
}
