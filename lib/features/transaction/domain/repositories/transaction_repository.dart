import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';

/// Interface for transaction repository operations.
abstract class TransactionRepository {
  /// Fetches all available categories for a workspace.
  Future<Result<List<CategoryModel>, AppException>> getCategories(String workspaceId);

  /// Fetches all transactions for a specific workspace.
  Future<Result<List<TransactionModel>, AppException>> getAllTransactions(String workspaceId);

  /// Creates a new transaction.
  Future<Result<TransactionModel, AppException>> createTransaction(TransactionModel transaction);

  /// Updates an existing transaction.
  Future<Result<TransactionModel, AppException>> updateTransaction(TransactionModel transaction);

  /// Deletes a transaction by its [id].
  Future<Result<void, AppException>> deleteTransaction(String id);
}
