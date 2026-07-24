/// Defines the date range filter for statistics.
enum StatisticsFilter {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month'),
  thisYear('This Year');

  const StatisticsFilter(this.label);
  final String label;

  /// Returns the start date for this filter relative to [now].
  DateTime getStartDate(DateTime now) {
    switch (this) {
      case StatisticsFilter.today:
        return DateTime(now.year, now.month, now.day);
      case StatisticsFilter.thisWeek:
        // Assuming week starts on Monday
        final int daysToSubtract = now.weekday - 1;
        return DateTime(now.year, now.month, now.day - daysToSubtract);
      case StatisticsFilter.thisMonth:
        return DateTime(now.year, now.month, 1);
      case StatisticsFilter.thisYear:
        return DateTime(now.year, 1, 1);
    }
  }

  /// Returns the end date for this filter relative to [now].
  DateTime getEndDate(DateTime now) {
    switch (this) {
      case StatisticsFilter.today:
        return DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
      case StatisticsFilter.thisWeek:
        final start = getStartDate(now);
        return start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59, milliseconds: 999));
      case StatisticsFilter.thisMonth:
        // Next month day 0 is the last day of this month
        final lastDay = DateTime(now.year, now.month + 1, 0);
        return DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59, 999);
      case StatisticsFilter.thisYear:
        return DateTime(now.year, 12, 31, 23, 59, 59, 999);
    }
  }
}
