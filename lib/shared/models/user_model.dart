import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// Represents the authenticated user's profile in Nestly.
///
/// This is distinct from Supabase's [User] — it represents the application-level
/// profile stored in the `profiles` table, enriched with app-specific fields.
///
/// Immutable via Freezed. Serialize/deserialize with [UserModel.fromJson] and [toJson].
@freezed
abstract class UserModel with _$UserModel {
  /// Creates a [UserModel].
  const factory UserModel({
    /// The unique user identifier (matches Supabase Auth UID).
    required String id,

    /// The user's email address.
    required String email,

    /// The user's display name.
    String? displayName,

    /// URL to the user's avatar image in Supabase Storage.
    String? avatarUrl,

    /// The timestamp when the profile was created.
    required DateTime createdAt,

    /// The timestamp when the profile was last updated.
    required DateTime updatedAt,
  }) = _UserModel;

  /// Deserializes a [UserModel] from a JSON [Map].
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
