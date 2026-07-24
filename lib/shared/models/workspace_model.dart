import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace_model.freezed.dart';
part 'workspace_model.g.dart';

/// Defines the type of workspace.
///
/// - [personal]: A single-user workspace. This is the default for MVP.
/// - [family]: A multi-user workspace with shared transactions and roles.
///   (Prepared for future implementation — not active in MVP.)
enum WorkspaceType {
  /// A personal workspace — only accessible by the owner.
  @JsonValue('personal')
  personal,

  /// A family workspace — shared with multiple members.
  /// Reserved for future Family Finance feature.
  @JsonValue('family')
  family,
}

/// Represents a Nestly workspace — the root container for financial data.
///
/// In MVP, every user automatically has one [WorkspaceType.personal] workspace.
/// Future versions will allow creating and switching to [WorkspaceType.family]
/// workspaces with shared members, transactions, and statistics.
///
/// Immutable via Freezed. Serialize/deserialize with [WorkspaceModel.fromJson] and [toJson].
@freezed
abstract class WorkspaceModel with _$WorkspaceModel {
  /// Creates a [WorkspaceModel].
  const factory WorkspaceModel({
    /// The unique workspace identifier.
    required String id,

    /// The display name of the workspace (e.g., "My Finance", "Family Budget").
    required String name,

    /// The type of workspace — personal or family.
    required WorkspaceType type,

    /// The ID of the user who owns this workspace.
    @JsonKey(name: 'owner_id') required String ownerId,

    /// The timestamp when the workspace was created.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// The timestamp when the workspace was last updated.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _WorkspaceModel;

  /// Deserializes a [WorkspaceModel] from a JSON [Map].
  factory WorkspaceModel.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceModelFromJson(json);
}
