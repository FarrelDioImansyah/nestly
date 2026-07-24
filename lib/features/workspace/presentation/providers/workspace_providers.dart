import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../services/local_storage/local_storage_service.dart';
import '../../../../shared/models/workspace_member_model.dart';
import '../../../../shared/models/workspace_model.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/workspace_remote_data_source.dart';
import '../../data/repositories/workspace_repository_impl.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../../domain/usecases/family_workspace_usecases.dart';
import '../../domain/usecases/switch_workspace_usecase.dart';

part 'workspace_providers.g.dart';

// ── Data Sources & Repositories ─────────────────────────────────────────────

@riverpod
WorkspaceRemoteDataSource workspaceRemoteDataSource(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return WorkspaceRemoteDataSource(client);
}

@riverpod
WorkspaceRepository workspaceRepository(Ref ref) {
  final remoteDataSource = ref.watch(workspaceRemoteDataSourceProvider);
  return WorkspaceRepositoryImpl(remoteDataSource);
}

@riverpod
SwitchWorkspaceUseCase switchWorkspaceUseCase(Ref ref) {
  final localStorage = ref.watch(localStorageServiceProvider);
  return SwitchWorkspaceUseCase(localStorage);
}

// ── Family Use Cases ─────────────────────────────────────────────────────────

@riverpod
CreateFamilyWorkspaceUseCase createFamilyWorkspaceUseCase(Ref ref) {
  return CreateFamilyWorkspaceUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
GetWorkspaceMembersUseCase getWorkspaceMembersUseCase(Ref ref) {
  return GetWorkspaceMembersUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
InviteMemberByEmailUseCase inviteMemberByEmailUseCase(Ref ref) {
  return InviteMemberByEmailUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
JoinWorkspaceWithCodeUseCase joinWorkspaceWithCodeUseCase(Ref ref) {
  return JoinWorkspaceWithCodeUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
UpdateMemberRoleUseCase updateMemberRoleUseCase(Ref ref) {
  return UpdateMemberRoleUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
RemoveMemberUseCase removeMemberUseCase(Ref ref) {
  return RemoveMemberUseCase(ref.watch(workspaceRepositoryProvider));
}

@riverpod
DeleteWorkspaceUseCase deleteWorkspaceUseCase(Ref ref) {
  return DeleteWorkspaceUseCase(ref.watch(workspaceRepositoryProvider));
}

// ── State Providers ─────────────────────────────────────────────────────────

/// Fetches all workspaces the currently authenticated user has access to.
/// If the user has no workspaces, automatically creates a personal workspace
/// with default categories (first-time setup).
@riverpod
Future<List<WorkspaceModel>> userWorkspaces(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return [];
  }

  final repository = ref.watch(workspaceRepositoryProvider);
  final result = await repository.getUserWorkspaces(user.id);

  return result.when(
    success: (workspaces) async {
      if (workspaces.isEmpty) {
        // First-time user: auto-provision personal workspace + categories
        final createResult = await repository.createPersonalWorkspace(userId: user.id);
        return createResult.when(
          success: (workspace) => [workspace],
          failure: (_) => <WorkspaceModel>[],
        );
      }
      return workspaces;
    },
    failure: (error) => throw error,
  );
}

/// Manages the ID of the currently active workspace.
@Riverpod(keepAlive: true)
class ActiveWorkspaceId extends _$ActiveWorkspaceId {
  @override
  String? build() {
    final localStorage = ref.watch(localStorageServiceProvider);
    
    // Attempt to load from local storage first.
    final savedId = localStorage.getString(AppConstants.keyActiveWorkspaceId);
    if (savedId != null && savedId.isNotEmpty) {
      return savedId;
    }

    // If not saved, wait for user workspaces to load and default to the first one.
    ref.listen<AsyncValue<List<WorkspaceModel>>>(userWorkspacesProvider, (previous, next) {
      if (next.hasValue && next.value!.isNotEmpty) {
        final defaultId = next.value!.first.id;
        if (state == null) {
          state = defaultId;
          ref.read(switchWorkspaceUseCaseProvider).execute(defaultId);
        }
      }
    });

    return null;
  }

  /// Switches the active workspace.
  Future<void> switchWorkspace(String workspaceId) async {
    state = workspaceId;
    await ref.read(switchWorkspaceUseCaseProvider).execute(workspaceId);
  }
}

/// Provides the full [WorkspaceModel] of the currently active workspace.
@riverpod
WorkspaceModel? currentWorkspace(Ref ref) {
  final activeId = ref.watch(activeWorkspaceIdProvider);
  final workspacesAsync = ref.watch(userWorkspacesProvider);

  if (activeId == null || !workspacesAsync.hasValue) {
    return null;
  }

  final workspaces = workspacesAsync.value!;
  try {
    return workspaces.firstWhere((w) => w.id == activeId);
  } catch (_) {
    if (workspaces.isNotEmpty) {
      final fallbackWorkspace = workspaces.first;
      Future.microtask(() {
        ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(fallbackWorkspace.id);
      });
      return fallbackWorkspace;
    }
    return null;
  }
}

/// Provides the membership list of the active workspace.
@riverpod
Future<List<Map<String, dynamic>>> activeWorkspaceMembers(Ref ref) async {
  final workspace = ref.watch(currentWorkspaceProvider);
  if (workspace == null || workspace.type != WorkspaceType.family) {
    return [];
  }

  final useCase = ref.watch(getWorkspaceMembersUseCaseProvider);
  final result = await useCase.execute(workspace.id);

  return result.when(
    success: (members) => members,
    failure: (error) => throw error,
  );
}

/// Controller for Family Workspace operations (Create, Join, Invite, Member updates).
@riverpod
class FamilyWorkspaceController extends _$FamilyWorkspaceController {
  @override
  FutureOr<void> build() {}

  /// Creates a family workspace.
  Future<void> createWorkspace(String name) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(createFamilyWorkspaceUseCaseProvider);
    final result = await useCase.execute(name: name, ownerId: user.id);

    result.when(
      success: (workspace) async {
        state = const AsyncData(null);
        ref.invalidate(userWorkspacesProvider);
        // Switch to the newly created workspace
        await ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(workspace.id);
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Joins a workspace using the code (Workspace ID).
  Future<void> joinWorkspace(String code) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(joinWorkspaceWithCodeUseCaseProvider);
    final result = await useCase.execute(workspaceId: code, userId: user.id);

    result.when(
      success: (workspace) async {
        state = const AsyncData(null);
        ref.invalidate(userWorkspacesProvider);
        await ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(workspace.id);
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Invites a user via their email address.
  Future<void> inviteMember(String email, WorkspaceRole role) async {
    final workspace = ref.read(currentWorkspaceProvider);
    if (workspace == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(inviteMemberByEmailUseCaseProvider);
    final result = await useCase.execute(
      workspaceId: workspace.id,
      email: email,
      role: role,
    );

    result.when(
      success: (_) {
        state = const AsyncData(null);
        ref.invalidate(activeWorkspaceMembersProvider);
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Updates a member's role (Owner only).
  Future<void> updateMemberRole(String userId, WorkspaceRole role) async {
    final workspace = ref.read(currentWorkspaceProvider);
    if (workspace == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(updateMemberRoleUseCaseProvider);
    final result = await useCase.execute(
      workspaceId: workspace.id,
      userId: userId,
      role: role,
    );

    result.when(
      success: (_) {
        state = const AsyncData(null);
        ref.invalidate(activeWorkspaceMembersProvider);
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Removes a member from the workspace (Owner only, or self to leave).
  Future<void> removeMember(String userId) async {
    final workspace = ref.read(currentWorkspaceProvider);
    if (workspace == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(removeMemberUseCaseProvider);
    final result = await useCase.execute(workspaceId: workspace.id, userId: userId);

    result.when(
      success: (_) async {
        state = const AsyncData(null);
        
        final user = ref.read(currentUserProvider);
        if (user != null && user.id == userId) {
          // If the user left themselves, invalidate workspaces and switch back to another
          ref.invalidate(userWorkspacesProvider);
          final workspaces = await ref.read(userWorkspacesProvider.future);
          if (workspaces.isNotEmpty) {
            await ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(workspaces.first.id);
          }
        } else {
          ref.invalidate(activeWorkspaceMembersProvider);
        }
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Deletes the workspace entirely (Owner only).
  Future<void> deleteWorkspace() async {
    final workspace = ref.read(currentWorkspaceProvider);
    if (workspace == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(deleteWorkspaceUseCaseProvider);
    final result = await useCase.execute(workspace.id);

    result.when(
      success: (_) async {
        state = const AsyncData(null);
        ref.invalidate(userWorkspacesProvider);
        final workspaces = await ref.read(userWorkspacesProvider.future);
        if (workspaces.isNotEmpty) {
          await ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(workspaces.first.id);
        }
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }
}
