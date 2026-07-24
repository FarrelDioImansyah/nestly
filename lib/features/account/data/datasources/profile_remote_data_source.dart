import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../shared/models/user_model.dart';

/// Remote data source for profile operations.
class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._client);
  final SupabaseClient _client;

  /// Fetches the profile for the given [userId].
  Future<UserModel> getProfile(String userId) async {
    final response = await _client
        .from(AppConstants.tableProfiles)
        .select()
        .eq('id', userId)
        .single();
    return UserModel.fromJson(response);
  }

  /// Updates the profile's [displayName] and [avatarUrl].
  Future<UserModel> updateProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    final Map<String, dynamic> data = {
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (displayName != null) data['full_name'] = displayName;
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;

    final response = await _client
        .from(AppConstants.tableProfiles)
        .update(data)
        .eq('id', userId)
        .select()
        .single();

    return UserModel.fromJson(response);
  }
}
