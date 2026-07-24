import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_provider.dart';

part 'auth_state_provider.g.dart';

/// Streams the current authentication state as a [bool].
///
/// Emits `true` when a user session is active, `false` when the user
/// is signed out or the session has expired.
///
/// The GoRouter in [AppRouter] listens to this provider and triggers
/// route guards whenever the auth state changes.
///
/// Usage:
/// ```dart
/// final isAuth = ref.watch(authStateProvider);
/// ```
@riverpod
Stream<bool> authState(Ref ref) {
  final SupabaseClient client = ref.watch(supabaseClientProvider);

  return client.auth.onAuthStateChange.map((AuthState event) {
    return event.session != null;
  });
}

/// Provides the currently authenticated [User], or `null` if signed out.
///
/// This is a synchronous read — it does not stream updates.
/// For reactive auth state, use [authStateProvider].
///
/// Usage:
/// ```dart
/// final user = ref.watch(currentUserProvider);
/// ```
@riverpod
User? currentUser(Ref ref) {
  final SupabaseClient client = ref.watch(supabaseClientProvider);
  return client.auth.currentUser;
}
