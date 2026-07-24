import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Sign out the currently authenticated user.
///
/// Delegates to [AuthRepository.signOut].
class LogoutUseCase {
  /// Creates a [LogoutUseCase] with the given [_repository].
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  /// Executes the sign-out operation.
  ///
  /// Returns a [Result<void, Exception>] — success means the session was cleared.
  Future<Result<void, Exception>> call() => _repository.signOut();
}
