import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/category_model.dart';
import '../entities/statistics_filter.dart';
import '../entities/statistics_summary.dart';
import '../repositories/statistics_repository.dart';

class GetStatisticsUseCase {
  const GetStatisticsUseCase(this._repository);
  final StatisticsRepository _repository;

  Future<Result<StatisticsSummary, AppException>> execute(String workspaceId, StatisticsFilter filter) async {
    final now = DateTime.now();
    final startDate = filter.getStartDate(now);
    final endDate = filter.getEndDate(now);

    // Fetch transactions in period
    final periodResult = await _repository.getTransactions(workspaceId, startDate, endDate);
    if (periodResult.isFailure) return Result.failure(periodResult.errorOrNull!);
    final periodTransactions = periodResult.valueOrNull!;

    // Fetch all transactions for total balance
    final allResult = await _repository.getAllTransactions(workspaceId);
    if (allResult.isFailure) return Result.failure(allResult.errorOrNull!);
    final allTransactions = allResult.valueOrNull!;

    // 1. Calculate Overall Balance
    double currentBalance = 0;
    for (final t in allTransactions) {
      if (t.type == 'income') {
        currentBalance += t.amount;
      } else {
        currentBalance -= t.amount;
      }
    }

    // 2. Aggregate Period Data
    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> expenseByCategory = {};
    final Map<String, CategoryModel> categoryMap = {}; // Keep track of category details for highest/lowest
    
    // Grouping for line/bar charts
    final Map<String, double> incomeByPeriod = {};
    final Map<String, double> expenseByPeriod = {};

    // Determine the date formatting pattern based on the filter
    String datePattern;
    switch (filter) {
      case StatisticsFilter.today:
        datePattern = 'HH:00'; // Hourly
        break;
      case StatisticsFilter.thisYear:
        datePattern = 'MMM'; // Monthly
        break;
      default:
        datePattern = 'dd MMM'; // Daily
    }
    final formatter = DateFormat(datePattern);

    for (final t in periodTransactions) {
      final dateKey = formatter.format(t.transactionDate.toLocal());

      if (t.type == 'income') {
        totalIncome += t.amount;
        incomeByPeriod[dateKey] = (incomeByPeriod[dateKey] ?? 0) + t.amount;
      } else {
        totalExpense += t.amount;
        expenseByPeriod[dateKey] = (expenseByPeriod[dateKey] ?? 0) + t.amount;

        // Group by category for Pie Chart
        final catId = t.categoryId;
        if (catId != null && t.category != null) {
          expenseByCategory[catId] = (expenseByCategory[catId] ?? 0) + t.amount;
          categoryMap[catId] = t.category!;
        }
      }
    }

    // 3. Find Highest and Lowest Expense Categories
    CategoryModel? highestCategory;
    CategoryModel? lowestCategory;
    double maxExpense = -1;
    double minExpense = double.infinity;

    expenseByCategory.forEach((catId, amount) {
      if (amount > maxExpense) {
        maxExpense = amount;
        highestCategory = categoryMap[catId];
      }
      if (amount < minExpense) {
        minExpense = amount;
        lowestCategory = categoryMap[catId];
      }
    });

    // 4. Averages and Totals
    final netCashFlow = totalIncome - totalExpense;
    final int daysInPeriod = endDate.difference(startDate).inDays == 0 ? 1 : endDate.difference(startDate).inDays;
    final averageDailyExpense = totalExpense / daysInPeriod;

    final summary = StatisticsSummary(
      filter: filter,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      currentBalance: currentBalance,
      netCashFlow: netCashFlow,
      averageDailyExpense: averageDailyExpense,
      highestExpenseCategory: highestCategory,
      lowestExpenseCategory: lowestCategory,
      totalTransactions: periodTransactions.length,
      transactions: periodTransactions,
      expenseByCategory: expenseByCategory,
      incomeByPeriod: incomeByPeriod,
      expenseByPeriod: expenseByPeriod,
    );

    return Result.success(summary);
  }
}
