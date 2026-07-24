import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';
import 'statistics_filter.dart';

/// Holds the aggregated data for the statistics screen.
class StatisticsSummary {
  const StatisticsSummary({
    required this.filter,
    required this.totalIncome,
    required this.totalExpense,
    required this.currentBalance,
    required this.netCashFlow,
    required this.averageDailyExpense,
    this.highestExpenseCategory,
    this.lowestExpenseCategory,
    required this.totalTransactions,
    required this.transactions,
    required this.expenseByCategory,
    required this.incomeByPeriod,
    required this.expenseByPeriod,
  });

  final StatisticsFilter filter;

  final double totalIncome;
  final double totalExpense;
  final double currentBalance;
  final double netCashFlow; // Income - Expense for this period
  final double averageDailyExpense;

  final CategoryModel? highestExpenseCategory;
  final CategoryModel? lowestExpenseCategory;

  final int totalTransactions;

  /// All transactions in the selected period.
  final List<TransactionModel> transactions;

  /// Data for the Pie Chart. (CategoryId -> Total Amount)
  final Map<String, double> expenseByCategory;

  /// Data for the Line/Bar Charts. (Date String -> Total Amount)
  final Map<String, double> incomeByPeriod;
  final Map<String, double> expenseByPeriod;
}
