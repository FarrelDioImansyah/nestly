import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

/// Implementation of [DashboardRepository].
class DashboardRepositoryImpl implements DashboardRepository {
  /// Creates a [DashboardRepositoryImpl].
  const DashboardRepositoryImpl(this._remoteDataSource);

  final DashboardRemoteDataSource _remoteDataSource;

  @override
  Future<Result<DashboardSummary, AppException>> getSummary(String workspaceId) async {
    try {
      final summary = await _remoteDataSource.getSummary(workspaceId);
      return Result.success(summary);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'DASHBOARD_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(
          message: 'Failed to fetch dashboard summary: ${e.message}',
          code: e.code,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'DASHBOARD_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(
          message: 'An unexpected error occurred while fetching dashboard summary.',
          code: 'UNKNOWN_DASHBOARD_ERROR',
        ),
      );
    }
  }
}
