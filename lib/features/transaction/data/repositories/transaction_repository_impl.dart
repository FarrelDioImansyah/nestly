import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_data_source.dart';

/// Implementation of [TransactionRepository].
class TransactionRepositoryImpl implements TransactionRepository {
  /// Creates a [TransactionRepositoryImpl].
  const TransactionRepositoryImpl(this._remoteDataSource);

  final TransactionRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<CategoryModel>, AppException>> getCategories(String workspaceId) async {
    try {
      final categories = await _remoteDataSource.getCategories(workspaceId);
      return Result.success(categories);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to fetch categories: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred while fetching categories.', code: 'UNKNOWN'),
      );
    }
  }

  @override
  Future<Result<List<TransactionModel>, AppException>> getAllTransactions(String workspaceId) async {
    try {
      final transactions = await _remoteDataSource.getAllTransactions(workspaceId);
      return Result.success(transactions);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to fetch transactions: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred while fetching transactions.', code: 'UNKNOWN'),
      );
    }
  }

  @override
  Future<Result<TransactionModel, AppException>> createTransaction(TransactionModel transaction) async {
    try {
      final created = await _remoteDataSource.createTransaction(transaction);
      return Result.success(created);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to create transaction: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred while creating transaction.', code: 'UNKNOWN'),
      );
    }
  }

  @override
  Future<Result<TransactionModel, AppException>> updateTransaction(TransactionModel transaction) async {
    try {
      final updated = await _remoteDataSource.updateTransaction(transaction);
      return Result.success(updated);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to update transaction: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred while updating transaction.', code: 'UNKNOWN'),
      );
    }
  }

  @override
  Future<Result<void, AppException>> deleteTransaction(String id) async {
    try {
      await _remoteDataSource.deleteTransaction(id);
      return const Result.success(null);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return Result.failure(
        AppException(message: 'Failed to delete transaction: ${e.message}', code: e.code),
      );
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'TRANSACTION_REPO', error: e, stackTrace: st);
      return const Result.failure(
        AppException(message: 'An unexpected error occurred while deleting transaction.', code: 'UNKNOWN'),
      );
    }
  }
}
