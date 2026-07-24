import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

part 'storage_service.g.dart';

/// Service for file and image operations using Supabase Storage.
///
/// Handles uploading, downloading, and deleting files from Supabase Storage
/// buckets. Common use cases include profile pictures and transaction receipts.
///
/// **Scaffolded — implementation in future phase.**
class StorageService {
  /// Creates a [StorageService] with the given [_supabaseService].
  const StorageService(this._supabaseService);

  final SupabaseService _supabaseService;

  /// Returns the [StorageFileApi] for the given [bucket].
  ///
  /// Use this to chain storage operations:
  /// ```dart
  /// final path = await storage.bucket('avatars').upload('user_id.jpg', bytes);
  /// ```
  StorageFileApi bucket(String bucket) {
    return _supabaseService.storage.from(bucket);
  }

  /// Uploads [bytes] to [bucket] at [path] and returns the public URL.
  ///
  /// **Not yet implemented.**
  Future<String> uploadFile({
    required String bucket,
    required String path,
    required List<int> bytes,
    String? contentType,
  }) {
    throw UnimplementedError('uploadFile — implement when needed');
  }

  /// Deletes the file at [path] from [bucket].
  ///
  /// **Not yet implemented.**
  Future<void> deleteFile({
    required String bucket,
    required String path,
  }) {
    throw UnimplementedError('deleteFile — implement when needed');
  }

  /// Returns the public URL for a file at [path] in [bucket].
  String getPublicUrl({required String bucket, required String path}) {
    return _supabaseService.storage.from(bucket).getPublicUrl(path);
  }
}

/// Provides the singleton [StorageService] instance.
@riverpod
StorageService storageService(Ref ref) {
  final SupabaseService supabase = ref.watch(supabaseServiceProvider);
  return StorageService(supabase);
}
