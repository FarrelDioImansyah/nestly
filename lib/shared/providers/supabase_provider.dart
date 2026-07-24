import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_provider.g.dart';

/// Provides the singleton [SupabaseClient] instance throughout the app.
///
/// This is the single entry point to access any Supabase client — auth,
/// database, storage, realtime, or functions.
///
/// The Supabase client is initialized in [main.dart] before this provider
/// is first accessed, so it is always ready to use.
///
/// Usage:
/// ```dart
/// final client = ref.watch(supabaseClientProvider);
/// ```
@riverpod
SupabaseClient supabaseClient(Ref ref) {
  return Supabase.instance.client;
}
