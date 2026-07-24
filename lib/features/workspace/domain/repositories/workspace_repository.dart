import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/workspace_member_model.dart';
import '../../../../shared/models/workspace_model.dart';

/// Interface for workspace repository operations.
abstract class WorkspaceRepository {
  /// Fetches all workspaces the user has access to.
  Future<Result<List<WorkspaceModel>, AppException>> getUserWorkspaces(String userId);

  /// Creates a personal workspace with default categories for a new user.
  Future<Result<WorkspaceModel, AppException>> createPersonalWorkspace({
    required String userId,
    String name,
  });

  /// Creates a new Family Workspace.
  Future<Result<WorkspaceModel, AppException>> createFamilyWorkspace({
    required String name,
    required String ownerId,
  });

  /// Fetches all members of a workspace, including their profile details.
  Future<Result<List<Map<String, dynamic>>, AppException>> getWorkspaceMembers(String workspaceId);

  /// Invites a member to a workspace by searching their email.
  Future<Result<void, AppException>> inviteMemberByEmail({
    required String workspaceId,
    required String email,
    required WorkspaceRole role,
  });

  /// Joins a workspace directly using a Workspace ID/Code.
  Future<Result<WorkspaceModel, AppException>> joinWorkspaceWithCode({
    required String workspaceId,
    required String userId,
  });

  /// Updates a member's role.
  Future<Result<void, AppException>> updateMemberRole({
    required String workspaceId,
    required String userId,
    required WorkspaceRole role,
  });

  /// Removes a member from a workspace.
  Future<Result<void, AppException>> removeMember({
    required String workspaceId,
    required String userId,
  });

  /// Deletes a workspace entirely.
  Future<Result<void, AppException>> deleteWorkspace(String workspaceId);
}
