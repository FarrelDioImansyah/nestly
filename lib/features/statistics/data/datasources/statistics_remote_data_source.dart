import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../shared/models/transaction_model.dart';

class StatisticsRemoteDataSource {
  const StatisticsRemoteDataSource(this._client);
  final SupabaseClient _client;

  /// Fetches transactions for the given workspace within the date range.
  Future<List<TransactionModel>> getTransactions(String workspaceId, DateTime startDate, DateTime endDate) async {
    final startString = startDate.toIso8601String();
    final endString = endDate.toIso8601String();

    final response = await _client
        .from(AppConstants.tableTransactions)
        .select('''
          *,
          ${AppConstants.tableCategories}(*)
        ''')
        .eq('workspace_id', workspaceId)
        .gte('transaction_date', startString)
        .lte('transaction_date', endString)
        .order('transaction_date', ascending: false);

    return (response as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  /// Fetches all transactions for a workspace to calculate the overall current balance.
  /// (In a real app, this should be optimized with a database function)
  Future<List<TransactionModel>> getAllTransactions(String workspaceId) async {
    final response = await _client
        .from(AppConstants.tableTransactions)
        .select()
        .eq('workspace_id', workspaceId);

    return (response as List).map((e) => TransactionModel.fromJson(e)).toList();
  }
}
