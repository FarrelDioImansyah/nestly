import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../entities/register_params.dart';
import '../repositories/auth_repository.dart';

/// Use case: Register a new user account.
///
/// Delegates to [AuthRepository.signUpWithEmail] which handles:
/// 1. Creating the Supabase Auth account
/// 2. Creating the user profile
/// 3. Initializing the personal workspace
/// 4. Inserting default categories
class RegisterUseCase {
  /// Creates a [RegisterUseCase] with the given [_repository].
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  /// Executes the registration operation.
  ///
  /// Returns a [Result] with the new [UserModel] on success, or an [Exception] on failure.
  Future<Result<UserModel, Exception>> call(RegisterParams params) =>
      _repository.signUpWithEmail(params);
}
