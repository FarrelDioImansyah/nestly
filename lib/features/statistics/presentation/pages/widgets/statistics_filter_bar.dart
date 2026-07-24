import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/statistics_filter.dart';
import '../../providers/statistics_providers.dart';

class StatisticsFilterBar extends ConsumerWidget {
  const StatisticsFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(statisticsFilterStateProvider);

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: StatisticsFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = StatisticsFilter.values[index];
          final isActive = filter == activeFilter;

          return FilterChip(
            label: Text(filter.label),
            selected: isActive,
            onSelected: (_) {
              ref.read(statisticsFilterStateProvider.notifier).setFilter(filter);
            },
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            labelStyle: TextStyle(
              color: isActive
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          );
        },
      ),
    );
  }
}
