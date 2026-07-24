import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  const GetProfileUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<UserModel, AppException>> execute(String userId) {
    return _repository.getProfile(userId);
  }
}

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<UserModel, AppException>> execute({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) {
    return _repository.updateProfile(
      userId: userId,
      displayName: displayName,
      avatarUrl: avatarUrl,
    );
  }
}
