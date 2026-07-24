import '../../../../core/utils/result.dart';
import '../entities/dashboard_summary.dart';
import '../repositories/dashboard_repository.dart';

/// Use case for fetching the dashboard summary.
class GetDashboardSummaryUseCase {
  /// Creates a [GetDashboardSummaryUseCase].
  const GetDashboardSummaryUseCase(this._repository);

  final DashboardRepository _repository;

  /// Executes the use case.
  Future<Result<DashboardSummary, Exception>> execute(String workspaceId) {
    return _repository.getSummary(workspaceId);
  }
}
