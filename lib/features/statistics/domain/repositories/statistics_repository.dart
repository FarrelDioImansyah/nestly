import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/transaction_model.dart';

abstract class StatisticsRepository {
  Future<Result<List<TransactionModel>, AppException>> getTransactions(String workspaceId, DateTime startDate, DateTime endDate);
  Future<Result<List<TransactionModel>, AppException>> getAllTransactions(String workspaceId);
}
