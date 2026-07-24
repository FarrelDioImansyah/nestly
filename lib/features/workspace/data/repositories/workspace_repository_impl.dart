import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/workspace_member_model.dart';
import '../../../../shared/models/workspace_model.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/workspace_remote_data_source.dart';

/// Implementation of [WorkspaceRepository].
class WorkspaceRepositoryImpl implements WorkspaceRepository {
  /// Creates a [WorkspaceRepositoryImpl].
  const WorkspaceRepositoryImpl(this._remoteDataSource);

  final WorkspaceRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<WorkspaceModel>, AppException>> getUserWorkspaces(String userId) async {
    try {
      final workspaces = await _remoteDataSource.getUserWorkspaces(userId);
      return Result.success(workspaces);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(
          message: 'Failed to fetch workspaces: ${e.message}',
          code: e.code,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(
          message: 'An unexpected error occurred while fetching workspaces.',
          code: 'UNKNOWN_WORKSPACE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Result<WorkspaceModel, AppException>> createPersonalWorkspace({
    required String userId,
    String name = 'My Finance',
  }) async {
    try {
      final workspace = await _remoteDataSource.createPersonalWorkspace(
        userId: userId,
        name: name,
      );
      return Result.success(workspace);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to create personal workspace: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'),
      );
    }
  }

  @override
  Future<Result<WorkspaceModel, AppException>> createFamilyWorkspace({
    required String name,
    required String ownerId,
  }) async {
    try {
      final workspace = await _remoteDataSource.createFamilyWorkspace(name: name, ownerId: ownerId);
      return Result.success(workspace);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to create workspace: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<List<Map<String, dynamic>>, AppException>> getWorkspaceMembers(String workspaceId) async {
    try {
      final members = await _remoteDataSource.getWorkspaceMembers(workspaceId);
      return Result.success(members);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to fetch members: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<void, AppException>> inviteMemberByEmail({
    required String workspaceId,
    required String email,
    required WorkspaceRole role,
  }) async {
    try {
      await _remoteDataSource.inviteMemberByEmail(
        workspaceId: workspaceId,
        email: email,
        role: role.name,
      );
      return const Result.success(null);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to invite member: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: e.toString().replaceAll('Exception: ', ''), code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<WorkspaceModel, AppException>> joinWorkspaceWithCode({
    required String workspaceId,
    required String userId,
  }) async {
    try {
      final workspace = await _remoteDataSource.joinWorkspaceWithCode(
        workspaceId: workspaceId,
        userId: userId,
      );
      return Result.success(workspace);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to join workspace: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: e.toString().replaceAll('Exception: ', ''), code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<void, AppException>> updateMemberRole({
    required String workspaceId,
    required String userId,
    required WorkspaceRole role,
  }) async {
    try {
      await _remoteDataSource.updateMemberRole(
        workspaceId: workspaceId,
        userId: userId,
        role: role.name,
      );
      return const Result.success(null);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to update role: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<void, AppException>> removeMember({
    required String workspaceId,
    required String userId,
  }) async {
    try {
      await _remoteDataSource.removeMember(workspaceId: workspaceId, userId: userId);
      return const Result.success(null);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to remove member: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<void, AppException>> deleteWorkspace(String workspaceId) async {
    try {
      await _remoteDataSource.deleteWorkspace(workspaceId);
      return const Result.success(null);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to delete workspace: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'WORKSPACE_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }
}
