import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remoteDataSource);
  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<Result<UserModel, AppException>> getProfile(String userId) async {
    try {
      final profile = await _remoteDataSource.getProfile(userId);
      return Result.success(profile);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'PROFILE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to load profile: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'PROFILE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<UserModel, AppException>> updateProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    try {
      final updated = await _remoteDataSource.updateProfile(
        userId: userId,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
      return Result.success(updated);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'PROFILE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to update profile: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'PROFILE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }
}
