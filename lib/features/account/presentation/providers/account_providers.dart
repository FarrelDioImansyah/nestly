import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/user_model.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/profile_remote_data_source.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/profile_usecases.dart';
import '../../domain/usecases/export_data_usecase.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../../transaction/presentation/providers/transaction_providers.dart';

part 'account_providers.g.dart';

// ── Data Sources & Repositories ─────────────────────────────────────────────

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProfileRemoteDataSource(client);
}

@riverpod
ProfileRepository profileRepository(Ref ref) {
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(remoteDataSource);
}

// ── Use Cases ───────────────────────────────────────────────────────────────

@riverpod
GetProfileUseCase getProfileUseCase(Ref ref) {
  return GetProfileUseCase(ref.watch(profileRepositoryProvider));
}

@riverpod
UpdateProfileUseCase updateProfileUseCase(Ref ref) {
  return UpdateProfileUseCase(ref.watch(profileRepositoryProvider));
}

// ── State Providers ─────────────────────────────────────────────────────────

/// Fetches the current user's profile from the `profiles` table.
@riverpod
Future<UserModel?> userProfile(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final useCase = ref.watch(getProfileUseCaseProvider);
  final result = await useCase.execute(user.id);

  return result.when(
    success: (profile) => profile,
    failure: (error) => throw error,
  );
}

/// Controller for profile update operations.
@riverpod
class ProfileController extends _$ProfileController {
  @override
  FutureOr<void> build() {}

  Future<void> updateProfile({String? displayName, String? avatarUrl}) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = const AsyncLoading();
    final useCase = ref.read(updateProfileUseCaseProvider);
    final result = await useCase.execute(
      userId: user.id,
      displayName: displayName,
      avatarUrl: avatarUrl,
    );

    result.when(
      success: (_) {
        state = const AsyncData(null);
        // Refresh the profile display
        ref.invalidate(userProfileProvider);
      },
      failure: (error) => state = AsyncError(error, StackTrace.current),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await ref.read(supabaseClientProvider).auth.signOut();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
ExportDataUseCase exportDataUseCase(Ref ref) {
  // We need to import the transaction repository
  // To avoid circular dependency, it's better to just watch it here.
  return ExportDataUseCase(ref.watch(transactionRepositoryProvider));
}

@riverpod
class ExportController extends _$ExportController {
  @override
  FutureOr<void> build() {}

  Future<String?> exportData() async {
    state = const AsyncLoading();
    final workspaceId = ref.read(activeWorkspaceIdProvider);
    
    if (workspaceId == null) {
      state = AsyncError('No active workspace', StackTrace.current);
      return null;
    }

    final useCase = ref.read(exportDataUseCaseProvider);
    final result = await useCase.execute(workspaceId);

    return result.when(
      success: (csv) {
        state = const AsyncData(null);
        return csv;
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
        return null;
      },
    );
  }
}

