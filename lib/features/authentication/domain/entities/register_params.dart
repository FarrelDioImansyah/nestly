/// Parameters required for user registration.
///
/// Encapsulates all registration fields in a single, type-safe object
/// passed from the presentation layer to the domain use case.
class RegisterParams {
  /// Creates [RegisterParams].
  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.password,
  });

  /// The user's full display name.
  final String fullName;

  /// The user's email address.
  final String email;

  /// The user's chosen password (plain text — never stored).
  final String password;
}
