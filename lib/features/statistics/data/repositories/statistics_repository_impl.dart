import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/statistics_remote_data_source.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  const StatisticsRepositoryImpl(this._remoteDataSource);
  final StatisticsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<TransactionModel>, AppException>> getTransactions(String workspaceId, DateTime startDate, DateTime endDate) async {
    try {
      final transactions = await _remoteDataSource.getTransactions(workspaceId, startDate, endDate);
      return Result.success(transactions);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'STATISTICS_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to fetch statistics: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'STATISTICS_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }

  @override
  Future<Result<List<TransactionModel>, AppException>> getAllTransactions(String workspaceId) async {
    try {
      final transactions = await _remoteDataSource.getAllTransactions(workspaceId);
      return Result.success(transactions);
    } on PostgrestException catch (e, st) {
      AppLogger.error('Supabase DB Error', tag: 'STATISTICS_REPO', error: e, stackTrace: st);
      return Result.failure(AppException(message: 'Failed to fetch balance: ${e.message}', code: e.code));
    } catch (e, st) {
      AppLogger.error('Unknown Error', tag: 'STATISTICS_REPO', error: e, stackTrace: st);
      return const Result.failure(AppException(message: 'An unexpected error occurred.', code: 'UNKNOWN'));
    }
  }
}
