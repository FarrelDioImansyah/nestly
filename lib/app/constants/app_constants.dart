/// Application-wide constants for Nestly.
///
/// Centralizes magic strings, numeric limits, and configuration values
/// so they can be changed in one place without hunting through the codebase.
class AppConstants {
  const AppConstants._();

  // ── App Metadata ─────────────────────────────────────────────────────────

  /// The display name of the application.
  static const String appName = 'Nestly';

  /// The current app version string shown in the UI.
  static const String appVersion = '1.0.0';

  // ── Supabase Table Names ──────────────────────────────────────────────────

  /// Supabase table: user profiles.
  static const String tableProfiles = 'profiles';

  /// Supabase table: financial transactions.
  static const String tableTransactions = 'transactions';

  /// Supabase table: transaction categories.
  static const String tableCategories = 'categories';

  /// Supabase table: workspaces (future — Family feature).
  static const String tableWorkspaces = 'workspaces';

  /// Supabase table: workspace members (future — Family feature).
  static const String tableWorkspaceMembers = 'workspace_members';

  // ── Pagination ────────────────────────────────────────────────────────────

  /// Default number of records to load per page.
  static const int defaultPageSize = 20;

  // ── Animation Durations ───────────────────────────────────────────────────

  /// Short animation (e.g., button press feedback).
  static const Duration animationShort = Duration(milliseconds: 150);

  /// Default animation (e.g., page transitions).
  static const Duration animationDefault = Duration(milliseconds: 300);

  /// Long animation (e.g., complex hero transitions).
  static const Duration animationLong = Duration(milliseconds: 500);

  // ── Local Storage Keys ────────────────────────────────────────────────────

  /// Key for storing the user's preferred theme mode.
  static const String keyThemeMode = 'theme_mode';

  /// Key for the last selected workspace ID (future — Family feature).
  static const String keyActiveWorkspaceId = 'active_workspace_id';
}
