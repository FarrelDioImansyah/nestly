import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/statistics_providers.dart';
import 'widgets/statistics_charts.dart';
import 'widgets/statistics_filter_bar.dart';
import 'widgets/statistics_summary_cards.dart';
import 'widgets/transaction_history_list.dart';

/// The statistics page showing financial insights, charts, and history.
class StatisticsPage extends ConsumerWidget {
  /// Creates a [StatisticsPage].
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(statisticsSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Bar (always visible)
          const StatisticsFilterBar(),
          
          // Main Content
          Expanded(
            child: summaryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
              data: (summary) {
                if (summary == null) {
                  return const Center(child: Text('No workspace selected.'));
                }

                if (summary.transactions.isEmpty) {
                  return const _EmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    // Trigger a refresh by invalidating the provider
                    ref.invalidate(statisticsSummaryProvider);
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      StatisticsSummaryCards(summary: summary),
                      const SizedBox(height: 24),
                      StatisticsCharts(summary: summary),
                      const SizedBox(height: 24),
                      TransactionHistoryList(summary: summary),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insert_chart_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Data Available',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'No transactions found for the selected period.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
