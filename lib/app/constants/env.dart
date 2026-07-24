import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Provides type-safe access to environment variables loaded from the `.env` file.
///
/// Usage:
/// ```dart
/// final url = Env.supabaseUrl;
/// ```
///
/// Throws [EnvironmentNotInitializedException] if accessed before [dotenv.load()] is called.
class Env {
  const Env._();

  /// The Supabase project URL.
  ///
  /// Example: `https://your-project.supabase.co`
  static String get supabaseUrl => _require('SUPABASE_URL');

  /// The Supabase anonymous (public) API key.
  static String get supabaseAnonKey => _require('SUPABASE_ANON_KEY');

  /// Reads a required environment variable.
  ///
  /// Throws an [EnvironmentNotInitializedException] if the variable is
  /// missing or empty, providing a clear error message during development.
  static String _require(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw EnvironmentNotInitializedException(
        'Environment variable "$key" is not set. '
        'Please add it to your .env file.',
      );
    }
    return value;
  }
}

/// Thrown when a required environment variable is missing or empty.
class EnvironmentNotInitializedException implements Exception {
  /// Creates an [EnvironmentNotInitializedException] with the given [message].
  const EnvironmentNotInitializedException(this.message);

  /// A description of the missing variable.
  final String message;

  @override
  String toString() => 'EnvironmentNotInitializedException: $message';
}
