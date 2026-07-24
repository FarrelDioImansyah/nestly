import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Send a password reset email.
///
/// Delegates to [AuthRepository.sendPasswordResetEmail].
class ResetPasswordUseCase {
  /// Creates a [ResetPasswordUseCase] with the given [_repository].
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  /// Executes the password reset email operation for the given [email].
  ///
  /// Returns a [Result<void, Exception>] — success means the email was sent.
  Future<Result<void, Exception>> call(String email) =>
      _repository.sendPasswordResetEmail(email);
}
