import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../data/datasources/dashboard_remote_data_source.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/usecases/get_dashboard_summary_usecase.dart';

part 'dashboard_providers.g.dart';

// ── Data Sources & Repositories ─────────────────────────────────────────────

@riverpod
DashboardRemoteDataSource dashboardRemoteDataSource(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return DashboardRemoteDataSource(client);
}

@riverpod
DashboardRepository dashboardRepository(Ref ref) {
  final remoteDataSource = ref.watch(dashboardRemoteDataSourceProvider);
  return DashboardRepositoryImpl(remoteDataSource);
}

@riverpod
GetDashboardSummaryUseCase getDashboardSummaryUseCase(Ref ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return GetDashboardSummaryUseCase(repository);
}

// ── State Providers ─────────────────────────────────────────────────────────

/// Provides the [DashboardSummary] for the currently active workspace.
///
/// Automatically re-fetches when the active workspace changes.
@riverpod
Future<DashboardSummary?> dashboardSummary(Ref ref) async {
  final activeWorkspaceId = ref.watch(activeWorkspaceIdProvider);
  if (activeWorkspaceId == null) {
    return null;
  }

  final useCase = ref.watch(getDashboardSummaryUseCaseProvider);
  final result = await useCase.execute(activeWorkspaceId);

  return result.when(
    success: (summary) => summary,
    failure: (error) => throw error,
  );
}
