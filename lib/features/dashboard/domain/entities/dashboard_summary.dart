import '../../../../shared/models/transaction_model.dart';

/// Represents the summary of financial activity for the dashboard.
class DashboardSummary {
  /// Creates a [DashboardSummary].
  const DashboardSummary({
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.todayIncome,
    required this.todayExpense,
    required this.todayTransactions,
  });

  /// The total balance across all time for the workspace.
  final double currentBalance;

  /// The total income across all time.
  final double totalIncome;

  /// The total expense across all time.
  final double totalExpense;

  /// The total income for today.
  final double todayIncome;

  /// The total expense for today.
  final double todayExpense;

  /// List of transactions that occurred today.
  final List<TransactionModel> todayTransactions;
}
