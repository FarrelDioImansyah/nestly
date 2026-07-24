import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../entities/dashboard_summary.dart';

/// Interface for dashboard repository operations.
abstract class DashboardRepository {
  /// Fetches the dashboard summary for the given [workspaceId].
  Future<Result<DashboardSummary, AppException>> getSummary(String workspaceId);
}
