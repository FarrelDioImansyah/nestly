/// A discriminated union type representing either a success or a failure.
///
/// Use [Result] as the return type of repository and service methods
/// to make error paths explicit — eliminating uncaught exceptions in the UI layer.
///
/// Example:
/// ```dart
/// Future<Result<UserModel, AppException>> getUserProfile(String id) async {
///   try {
///     final data = await _db.from('profiles').select().eq('id', id).single();
///     return Result.success(UserModel.fromJson(data));
///   } catch (e) {
///     return Result.failure(NetworkException.databaseError(e.toString()));
///   }
/// }
///
/// // In the presentation layer:
/// final result = await getUserProfile(userId);
/// result.when(
///   success: (user) => setState(() => _user = user),
///   failure: (error) => showSnackBar(error.message),
/// );
/// ```
sealed class Result<T, E extends Exception> {
  const Result();

  // ── Constructors ──────────────────────────────────────────────────────────

  /// Creates a successful [Result] wrapping [value].
  const factory Result.success(T value) = Success<T, E>;

  /// Creates a failure [Result] wrapping [error].
  const factory Result.failure(E error) = Failure<T, E>;

  // ── Accessors ─────────────────────────────────────────────────────────────

  /// Returns `true` if this result is a [Success].
  bool get isSuccess => this is Success<T, E>;

  /// Returns `true` if this result is a [Failure].
  bool get isFailure => this is Failure<T, E>;

  /// Returns the success value, or `null` if this is a [Failure].
  T? get valueOrNull => switch (this) {
        Success(:final value) => value,
        Failure() => null,
      };

  /// Returns the failure error, or `null` if this is a [Success].
  E? get errorOrNull => switch (this) {
        Success() => null,
        Failure(:final error) => error,
      };

  // ── Pattern Matching ──────────────────────────────────────────────────────

  /// Executes [onSuccess] if this is a [Success], or [onFailure] if [Failure].
  ///
  /// Returns the result of whichever branch was executed.
  R when<R>({
    required R Function(T value) success,
    required R Function(E error) failure,
  }) =>
      switch (this) {
        Success(:final value) => success(value),
        Failure(:final error) => failure(error),
      };

  /// Transforms the success value using [transform], leaving failures unchanged.
  Result<R, E> map<R>(R Function(T value) transform) => switch (this) {
        Success(:final value) => Result.success(transform(value)),
        Failure(:final error) => Result.failure(error),
      };
}

/// The success variant of [Result].
final class Success<T, E extends Exception> extends Result<T, E> {
  /// Creates a [Success] wrapping [value].
  const Success(this.value);

  /// The wrapped success value.
  final T value;
}

/// The failure variant of [Result].
final class Failure<T, E extends Exception> extends Result<T, E> {
  /// Creates a [Failure] wrapping [error].
  const Failure(this.error);

  /// The wrapped error.
  final E error;
}
