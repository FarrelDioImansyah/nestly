import 'package:intl/intl.dart';

/// Extension methods on [DateTime] for date formatting in Nestly.
///
/// All formatting uses the [intl] package for locale-aware output.
extension DateTimeExtension on DateTime {
  // ── Formatters ────────────────────────────────────────────────────────────

  /// Formats as `dd MMM yyyy` — e.g., `20 Jul 2026`.
  String get toDisplayDate => DateFormat('dd MMM yyyy').format(this);

  /// Formats as `EEEE, dd MMM yyyy` — e.g., `Sunday, 20 Jul 2026`.
  String get toFullDate => DateFormat('EEEE, dd MMM yyyy').format(this);

  /// Formats as `MMM yyyy` — e.g., `Jul 2026` (for monthly summaries).
  String get toMonthYear => DateFormat('MMM yyyy').format(this);

  /// Formats as `HH:mm` — e.g., `14:30`.
  String get toTime => DateFormat('HH:mm').format(this);

  /// Formats as `dd/MM/yyyy` — e.g., `20/07/2026`.
  String get toShortDate => DateFormat('dd/MM/yyyy').format(this);

  /// Formats as `yyyy-MM-dd` — ISO date format, suitable for API calls.
  String get toIsoDate => DateFormat('yyyy-MM-dd').format(this);

  // ── Comparison Helpers ────────────────────────────────────────────────────

  /// Returns `true` if this date is today.
  bool get isToday {
    final DateTime now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns `true` if this date was yesterday.
  bool get isYesterday {
    final DateTime yesterday =
        DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns `true` if this date is in the current month.
  bool get isThisMonth {
    final DateTime now = DateTime.now();
    return year == now.year && month == now.month;
  }

  // ── Convenience ───────────────────────────────────────────────────────────

  /// Returns the first day of the month at midnight.
  DateTime get startOfMonth => DateTime(year, month);

  /// Returns the last day of the month at 23:59:59.
  DateTime get endOfMonth =>
      DateTime(year, month + 1).subtract(const Duration(seconds: 1));

  /// Returns a relative label: "Today", "Yesterday", or [toDisplayDate].
  String get toRelativeLabel {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    return toDisplayDate;
  }
}
