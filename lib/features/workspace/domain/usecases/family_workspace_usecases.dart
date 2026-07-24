import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/workspace_member_model.dart';
import '../../../../shared/models/workspace_model.dart';
import '../repositories/workspace_repository.dart';

class CreateFamilyWorkspaceUseCase {
  const CreateFamilyWorkspaceUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<WorkspaceModel, AppException>> execute({
    required String name,
    required String ownerId,
  }) {
    return _repository.createFamilyWorkspace(name: name, ownerId: ownerId);
  }
}

class GetWorkspaceMembersUseCase {
  const GetWorkspaceMembersUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<List<Map<String, dynamic>>, AppException>> execute(String workspaceId) {
    return _repository.getWorkspaceMembers(workspaceId);
  }
}

class InviteMemberByEmailUseCase {
  const InviteMemberByEmailUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<void, AppException>> execute({
    required String workspaceId,
    required String email,
    required WorkspaceRole role,
  }) {
    return _repository.inviteMemberByEmail(
      workspaceId: workspaceId,
      email: email,
      role: role,
    );
  }
}

class JoinWorkspaceWithCodeUseCase {
  const JoinWorkspaceWithCodeUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<WorkspaceModel, AppException>> execute({
    required String workspaceId,
    required String userId,
  }) {
    return _repository.joinWorkspaceWithCode(
      workspaceId: workspaceId,
      userId: userId,
    );
  }
}

class UpdateMemberRoleUseCase {
  const UpdateMemberRoleUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<void, AppException>> execute({
    required String workspaceId,
    required String userId,
    required WorkspaceRole role,
  }) {
    return _repository.updateMemberRole(
      workspaceId: workspaceId,
      userId: userId,
      role: role,
    );
  }
}

class RemoveMemberUseCase {
  const RemoveMemberUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<void, AppException>> execute({
    required String workspaceId,
    required String userId,
  }) {
    return _repository.removeMember(
      workspaceId: workspaceId,
      userId: userId,
    );
  }
}

class DeleteWorkspaceUseCase {
  const DeleteWorkspaceUseCase(this._repository);
  final WorkspaceRepository _repository;

  Future<Result<void, AppException>> execute(String workspaceId) {
    return _repository.deleteWorkspace(workspaceId);
  }
}
