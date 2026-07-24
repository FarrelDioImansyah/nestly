import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/models/category_model.dart';
import '../../../domain/entities/statistics_summary.dart';

class StatisticsCharts extends StatefulWidget {
  const StatisticsCharts({super.key, required this.summary});
  final StatisticsSummary summary;

  @override
  State<StatisticsCharts> createState() => _StatisticsChartsState();
}

class _StatisticsChartsState extends State<StatisticsCharts> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.summary.totalExpense > 0) ...[
          const Text(
            'Expense Breakdown',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildPieChart(context),
          const SizedBox(height: 32),
        ],

        if (widget.summary.incomeByPeriod.isNotEmpty || widget.summary.expenseByPeriod.isNotEmpty) ...[
          const Text(
            'Income vs Expense',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildBarChart(context),
        ],
      ],
    );
  }

  Widget _buildPieChart(BuildContext context) {
    final expenseMap = widget.summary.expenseByCategory;
    if (expenseMap.isEmpty) return const SizedBox.shrink();

    final categories = widget.summary.transactions
        .map((t) => t.category)
        .whereType<CategoryModel>()
        .toSet()
        .toList();

    // Map categories by ID for quick lookup
    final catMap = {for (var c in categories) c.id: c};
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    int i = 0;
    final List<PieChartSectionData> sections = [];
    final List<Widget> legends = [];

    expenseMap.forEach((catId, amount) {
      final isTouched = i == _touchedPieIndex;
      final radius = isTouched ? 60.0 : 50.0;
      final cat = catMap[catId];
      final color = cat != null ? _parseColor(cat.color) : Colors.grey;
      final percentage = (amount / widget.summary.totalExpense) * 100;

      sections.add(
        PieChartSectionData(
          color: color,
          value: amount,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: radius,
          titleStyle: TextStyle(
            fontSize: isTouched ? 14 : 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );

      legends.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(cat?.name ?? 'Unknown', style: const TextStyle(fontSize: 12))),
              Text(currencyFormatter.format(amount), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );

      i++;
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (FlTouchEvent event, pieTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                        _touchedPieIndex = -1;
                        return;
                      }
                      _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: sections,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...legends,
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    // Combine keys from income and expense to determine X axis
    final Set<String> keys = {...widget.summary.incomeByPeriod.keys, ...widget.summary.expenseByPeriod.keys};
    final sortedKeys = keys.toList()..sort(); // Very basic sort, might need date parsing for true chronologial sorting depending on the datePattern

    if (sortedKeys.isEmpty) return const SizedBox.shrink();

    final List<BarChartGroupData> barGroups = [];
    int xIndex = 0;

    double maxY = 0;

    for (final key in sortedKeys) {
      final inc = widget.summary.incomeByPeriod[key] ?? 0;
      final exp = widget.summary.expenseByPeriod[key] ?? 0;

      if (inc > maxY) maxY = inc;
      if (exp > maxY) maxY = exp;

      barGroups.add(
        BarChartGroupData(
          x: xIndex,
          barRods: [
            BarChartRodData(toY: inc, color: Colors.green, width: 8, borderRadius: BorderRadius.circular(4)),
            BarChartRodData(toY: exp, color: Colors.red, width: 8, borderRadius: BorderRadius.circular(4)),
          ],
        ),
      );
      xIndex++;
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.only(top: 24, right: 16, left: 8, bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY == 0 ? 100 : maxY * 1.2, // Add 20% headroom
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= sortedKeys.length) return const SizedBox.shrink();
                  // Truncate long labels
                  String text = sortedKeys[index];
                  if (text.length > 6) text = text.substring(0, 6);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(text, style: const TextStyle(fontSize: 10)),
                  );
                },
                reservedSize: 28,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  String text = '';
                  if (value >= 1000000) {
                    text = '${(value / 1000000).toStringAsFixed(1)}M';
                  } else if (value >= 1000) {
                    text = '${(value / 1000).toStringAsFixed(0)}K';
                  } else {
                    text = value.toStringAsFixed(0);
                  }
                  return Text(text, style: const TextStyle(fontSize: 10));
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY == 0 ? 10 : (maxY / 5),
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: barGroups,
        ),
      ),
    );
  }

  Color _parseColor(String colorHex) {
    try {
      final hex = colorHex.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}
