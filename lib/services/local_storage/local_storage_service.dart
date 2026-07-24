import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'local_storage_service.g.dart';

/// Service for reading and writing persistent local data using SharedPreferences.
///
/// Used for lightweight, non-sensitive user preferences such as:
/// - Theme mode (light/dark)
/// - Last used email (remember me feature)
/// - Last selected workspace ID (future)
class LocalStorageService {
  /// Creates a [LocalStorageService] backed by [_prefs].
  const LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  // ── String ─────────────────────────────────────────────────────────────────

  /// Reads a [String] value for the given [key].
  ///
  /// Returns `null` if the key does not exist.
  String? getString(String key) => _prefs.getString(key);

  /// Writes a [String] [value] for the given [key].
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  // ── Bool ───────────────────────────────────────────────────────────────────

  /// Reads a [bool] value for the given [key].
  ///
  /// Returns `null` if the key does not exist.
  bool? getBool(String key) => _prefs.getBool(key);

  /// Writes a [bool] [value] for the given [key].
  Future<void> setBool(String key, bool value) =>
      _prefs.setBool(key, value);

  // ── Remove / Clear ─────────────────────────────────────────────────────────

  /// Removes the value associated with [key].
  Future<void> remove(String key) => _prefs.remove(key);

  /// Clears all stored values.
  Future<void> clear() => _prefs.clear();
}

/// Provides an initialized [LocalStorageService] instance.
///
/// Must be overridden in [main.dart] with the actual [SharedPreferences]
/// instance after calling [SharedPreferences.getInstance()].
@riverpod
LocalStorageService localStorageService(Ref ref) {
  // This will be overridden at app startup in main.dart.
  throw UnimplementedError(
    'localStorageServiceProvider must be overridden with a real '
    'SharedPreferences instance before use.',
  );
}
