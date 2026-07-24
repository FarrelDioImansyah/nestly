import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../domain/entities/dashboard_summary.dart';

/// Remote data source for dashboard operations.
class DashboardRemoteDataSource {
  /// Creates a [DashboardRemoteDataSource].
  const DashboardRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Fetches the dashboard summary for a specific workspace.
  Future<DashboardSummary> getSummary(String workspaceId) async {
    // We do two queries:
    // 1. All transactions for balance calculation (in a real app, this might be a grouped query or RPC)
    // 2. Today's transactions with joined categories

    final today = DateTime.now();
    // Start of today in local time, formatted for Supabase (YYYY-MM-DD)
    final dateString = "${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    // Fetch all transactions to calculate total balance
    // (Optimization: In a large app, use RPC to sum amounts rather than fetching all rows)
    final allTransactionsResponse = await _client
        .from(AppConstants.tableTransactions)
        .select('type, amount')
        .eq('workspace_id', workspaceId);

    double currentBalance = 0;
    double totalIncome = 0;
    double totalExpense = 0;
    for (final dynamic row in (allTransactionsResponse as List)) {
      final map = Map<String, dynamic>.from(row as Map);
      final type = map['type'] as String;
      final amount = double.parse(map['amount'].toString());
      if (type == 'income') {
        currentBalance += amount;
        totalIncome += amount;
      } else {
        currentBalance -= amount;
        totalExpense += amount;
      }
    }

    // Fetch today's transactions with category data
    final todayTransactionsResponse = await _client
        .from(AppConstants.tableTransactions)
        .select('''
          *,
          ${AppConstants.tableCategories}(*)
        ''')
        .eq('workspace_id', workspaceId)
        .eq('transaction_date', dateString)
        .order('created_at', ascending: false);

    double todayIncome = 0;
    double todayExpense = 0;
    final List<TransactionModel> todayTransactions = [];

    for (final row in (todayTransactionsResponse as List)) {
      final map = Map<String, dynamic>.from(row);
      final transaction = TransactionModel.fromJson(map);
      todayTransactions.add(transaction);

      if (transaction.type == 'income') {
        todayIncome += transaction.amount;
      } else {
        todayExpense += transaction.amount;
      }
    }

    return DashboardSummary(
      currentBalance: currentBalance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      todayIncome: todayIncome,
      todayExpense: todayExpense,
      todayTransactions: todayTransactions,
    );
  }
}
