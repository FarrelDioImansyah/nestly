import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/providers/supabase_provider.dart';

part 'supabase_service.g.dart';

/// A centralized service wrapper around the [SupabaseClient].
///
/// Provides typed, named accessors to the Supabase client's sub-services.
/// This avoids calling [Supabase.instance.client] directly in feature code
/// and makes the dependency explicit and injectable.
///
/// Accessed via [supabaseServiceProvider].
class SupabaseService {
  /// Creates a [SupabaseService] with the given [_client].
  const SupabaseService(this._client);

  final SupabaseClient _client;

  /// The Supabase Auth client — used for sign-in, sign-up, and session management.
  GoTrueClient get auth => _client.auth;

  /// The raw [SupabaseClient] — use sparingly; prefer typed accessors.
  SupabaseClient get client => _client;

  /// The Supabase Storage client — used for file uploads and downloads.
  SupabaseStorageClient get storage => _client.storage;
}

/// Provides the singleton [SupabaseService] instance.
@riverpod
SupabaseService supabaseService(Ref ref) {
  final SupabaseClient client = ref.watch(supabaseClientProvider);
  return SupabaseService(client);
}
