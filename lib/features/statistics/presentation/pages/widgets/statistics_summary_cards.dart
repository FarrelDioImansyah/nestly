import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/statistics_summary.dart';

class StatisticsSummaryCards extends StatelessWidget {
  const StatisticsSummaryCards({super.key, required this.summary});
  final StatisticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Column(
      children: [
        // Main Cards
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Income',
                amount: summary.totalIncome,
                formatter: currencyFormatter,
                color: Colors.green,
                icon: Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SummaryCard(
                title: 'Expense',
                amount: summary.totalExpense,
                formatter: currencyFormatter,
                color: Colors.red,
                icon: Icons.arrow_upward,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Secondary Cards
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Net Flow',
                amount: summary.netCashFlow,
                formatter: currencyFormatter,
                color: summary.netCashFlow >= 0 ? Colors.blue : Colors.orange,
                icon: Icons.swap_vert,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SummaryCard(
                title: 'Avg Daily',
                amount: summary.averageDailyExpense,
                formatter: currencyFormatter,
                color: Colors.grey,
                icon: Icons.calendar_today,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Insight Row
        if (summary.highestExpenseCategory != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Top Expense Category', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        summary.highestExpenseCategory!.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Text(
                  currencyFormatter.format(summary.expenseByCategory[summary.highestExpenseCategory!.id] ?? 0),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
          )
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.formatter,
    required this.color,
    required this.icon,
  });

  final String title;
  final double amount;
  final NumberFormat formatter;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatter.format(amount),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
