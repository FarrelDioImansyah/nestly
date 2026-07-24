import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../repositories/auth_repository.dart';

/// Use case: Sign in a user with email and password.
///
/// Single-responsibility class that delegates to [AuthRepository.signInWithEmail].
/// The presentation layer calls this use case rather than the repository directly.
class LoginUseCase {
  /// Creates a [LoginUseCase] with the given [_repository].
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  /// Executes the login operation.
  ///
  /// Returns a [Result] with the [UserModel] on success, or an [Exception] on failure.
  Future<Result<UserModel, Exception>> call({
    required String email,
    required String password,
  }) =>
      _repository.signInWithEmail(email: email, password: password);
}
