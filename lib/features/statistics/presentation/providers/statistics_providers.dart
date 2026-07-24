import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../data/datasources/statistics_remote_data_source.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../domain/entities/statistics_filter.dart';
import '../../domain/entities/statistics_summary.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/usecases/get_statistics_usecase.dart';

part 'statistics_providers.g.dart';

// ── Data Sources & Repositories ─────────────────────────────────────────────

@riverpod
StatisticsRemoteDataSource statisticsRemoteDataSource(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return StatisticsRemoteDataSource(client);
}

@riverpod
StatisticsRepository statisticsRepository(Ref ref) {
  final remoteDataSource = ref.watch(statisticsRemoteDataSourceProvider);
  return StatisticsRepositoryImpl(remoteDataSource);
}

// ── Use Cases ───────────────────────────────────────────────────────────────

@riverpod
GetStatisticsUseCase getStatisticsUseCase(Ref ref) {
  final repository = ref.watch(statisticsRepositoryProvider);
  return GetStatisticsUseCase(repository);
}

// ── State Providers ─────────────────────────────────────────────────────────

/// Provides the active [StatisticsFilter].
@riverpod
class StatisticsFilterState extends _$StatisticsFilterState {
  @override
  StatisticsFilter build() => StatisticsFilter.thisMonth;

  void setFilter(StatisticsFilter filter) {
    state = filter;
  }
}

/// Provides the [StatisticsSummary] for the currently active workspace and filter.
@riverpod
Future<StatisticsSummary?> statisticsSummary(Ref ref) async {
  final workspaceId = ref.watch(activeWorkspaceIdProvider);
  if (workspaceId == null) {
    return null;
  }

  final filter = ref.watch(statisticsFilterStateProvider);
  
  // Also watch the dashboard summary provider so that if a transaction is added/edited/deleted,
  // this provider will also rebuild and fetch the fresh data.
  // We don't use the value, just watching it to trigger a refresh.
  ref.watch(dashboardSummaryProvider);

  final useCase = ref.watch(getStatisticsUseCaseProvider);
  final result = await useCase.execute(workspaceId, filter);

  return result.when(
    success: (summary) => summary,
    failure: (error) => throw error,
  );
}
