import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../repositories/transaction_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);
  final TransactionRepository _repository;

  Future<Result<List<CategoryModel>, AppException>> execute(String workspaceId) {
    return _repository.getCategories(workspaceId);
  }
}

class CreateTransactionUseCase {
  const CreateTransactionUseCase(this._repository);
  final TransactionRepository _repository;

  Future<Result<TransactionModel, AppException>> execute(TransactionModel transaction) {
    return _repository.createTransaction(transaction);
  }
}

class UpdateTransactionUseCase {
  const UpdateTransactionUseCase(this._repository);
  final TransactionRepository _repository;

  Future<Result<TransactionModel, AppException>> execute(TransactionModel transaction) {
    return _repository.updateTransaction(transaction);
  }
}

class DeleteTransactionUseCase {
  const DeleteTransactionUseCase(this._repository);
  final TransactionRepository _repository;

  Future<Result<void, AppException>> execute(String id) {
    return _repository.deleteTransaction(id);
  }
}
