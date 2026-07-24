import 'package:freezed_annotation/freezed_annotation.dart';

part 'workspace_member_model.freezed.dart';
part 'workspace_member_model.g.dart';

/// Defines the role of a member within a workspace.
///
/// - [owner]: Full control — can manage all members and settings.
/// - [admin]: Can manage transactions and members, but cannot delete workspace.
/// - [member]: Can view and add transactions only.
///
/// Reserved for future Family Finance feature — not active in MVP.
enum WorkspaceRole {
  /// The workspace creator with full administrative control.
  @JsonValue('owner')
  owner,

  /// An admin with elevated permissions but not full ownership.
  @JsonValue('admin')
  admin,

  /// A standard member with limited permissions.
  @JsonValue('member')
  member,
}

/// Represents the relationship between a [user] and a [workspace].
///
/// Each record in the `workspace_members` table maps a user to a workspace
/// with a specific [WorkspaceRole]. This junction model supports:
///
/// - Role-based access control (RBAC)
/// - Future Family workspace membership management
///
/// **Architecture only — no implementation in MVP.**
///
/// Immutable via Freezed. Serialize/deserialize with [WorkspaceMemberModel.fromJson] and [toJson].
@freezed
abstract class WorkspaceMemberModel with _$WorkspaceMemberModel {
  /// Creates a [WorkspaceMemberModel].
  const factory WorkspaceMemberModel({
    /// The workspace this membership belongs to.
    required String workspaceId,

    /// The user who is a member of the workspace.
    required String userId,

    /// The role the user has within the workspace.
    required WorkspaceRole role,

    /// The timestamp when this member joined the workspace.
    required DateTime joinedAt,
  }) = _WorkspaceMemberModel;

  /// Deserializes a [WorkspaceMemberModel] from a JSON [Map].
  factory WorkspaceMemberModel.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceMemberModelFromJson(json);
}
