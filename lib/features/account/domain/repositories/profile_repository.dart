import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';

abstract class ProfileRepository {
  Future<Result<UserModel, AppException>> getProfile(String userId);

  Future<Result<UserModel, AppException>> updateProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  });
}
