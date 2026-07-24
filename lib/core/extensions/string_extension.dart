/// Extension methods on [String] for common text operations in Nestly.
extension StringExtension on String {
  // ── Capitalization ────────────────────────────────────────────────────────

  /// Capitalizes the first letter of the string.
  ///
  /// Example: `'hello world'.capitalize()` → `'Hello world'`
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first letter of each word.
  ///
  /// Example: `'hello world'.toTitleCase()` → `'Hello World'`
  String toTitleCase() {
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  // ── Validation ────────────────────────────────────────────────────────────

  /// Returns `true` if the string is a valid email address.
  bool get isValidEmail {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  /// Returns `true` if the string represents a valid positive number.
  bool get isValidAmount {
    final double? value = double.tryParse(this);
    return value != null && value > 0;
  }

  /// Returns `true` if the string is not null and not empty (alias for convenience).
  bool get isNotNullOrEmpty => isNotEmpty;

  // ── Formatting ────────────────────────────────────────────────────────────

  /// Truncates the string to [maxLength] and appends `...` if truncated.
  ///
  /// Example: `'Hello World'.truncate(5)` → `'Hello...'`
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  /// Removes all leading and trailing whitespace and collapses internal spaces.
  String get normalized => trim().replaceAll(RegExp(r'\s+'), ' ');
}
