import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

part 'database_service.g.dart';

/// Generic database service for Supabase PostgREST table operations.
///
/// Provides a thin, typed wrapper over the Supabase query builder.
/// Feature-specific repositories will use this service to perform
/// concrete queries against named tables.
///
/// **Scaffolded — concrete queries implemented per-feature in future phase.**
class DatabaseService {
  /// Creates a [DatabaseService] with the given [_supabaseService].
  const DatabaseService(this._supabaseService);

  final SupabaseService _supabaseService;

  /// Returns a [SupabaseQueryBuilder] for the given [table].
  ///
  /// Use this to chain query operations:
  /// ```dart
  /// final rows = await db.from('transactions').select().eq('user_id', userId);
  /// ```
  SupabaseQueryBuilder from(String table) {
    return _supabaseService.client.from(table);
  }

  /// Executes a raw RPC (Remote Procedure Call) function on the database.
  ///
  /// **Not yet implemented.**
  Future<dynamic> rpc(String functionName, {Map<String, dynamic>? params}) {
    throw UnimplementedError('rpc — implement when needed');
  }
}

/// Provides the singleton [DatabaseService] instance.
@riverpod
DatabaseService databaseService(Ref ref) {
  final SupabaseService supabase = ref.watch(supabaseServiceProvider);
  return DatabaseService(supabase);
}
