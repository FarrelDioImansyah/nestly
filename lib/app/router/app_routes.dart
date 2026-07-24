/// Defines all named route paths and names for Nestly.
///
/// Centralizing routes in one file prevents typos and makes
/// refactoring route paths a single-file change.
///
/// Usage:
/// ```dart
/// context.go(AppRoutes.dashboard);
/// context.goNamed(AppRoutes.loginName);
/// ```
class AppRoutes {
  const AppRoutes._();

  // ── Route Paths ───────────────────────────────────────────────────────────

  /// Splash screen — shown on app launch while auth state is determined.
  static const String splash = '/';

  /// Login screen — unauthenticated entry point.
  static const String login = '/login';

  /// Registration screen — new user sign-up.
  static const String register = '/register';

  /// Forgot password screen — for unauthenticated password recovery.
  static const String forgotPassword = '/forgot-password';

  /// Dashboard — main home screen (auth-guarded).
  static const String dashboard = '/dashboard';

  /// Statistics — financial insights and charts (auth-guarded).
  static const String statistics = '/statistics';

  /// Account — user profile and settings (auth-guarded).
  static const String account = '/account';

  /// Add Transaction — form to record a new transaction (auth-guarded).
  static const String addTransaction = '/transaction/add';

  // ── Route Names (for goNamed / namedLocation) ─────────────────────────────

  /// Named route for [splash].
  static const String splashName = 'splash';

  /// Named route for [login].
  static const String loginName = 'login';

  /// Named route for [register].
  static const String registerName = 'register';

  /// Named route for [forgotPassword].
  static const String forgotPasswordName = 'forgot-password';

  /// Named route for [dashboard].
  static const String dashboardName = 'dashboard';

  /// Named route for [statistics].
  static const String statisticsName = 'statistics';

  /// Named route for [account].
  static const String accountName = 'account';

  /// Named route for [addTransaction].
  static const String addTransactionName = 'add-transaction';

  // ── Future Route Paths (workspace / family — reserved) ───────────────────

  /// Workspace switcher screen (future — Family feature).
  static const String workspace = '/workspace';

  /// Family management screen (future — Family feature).
  static const String family = '/family';

  /// Named route for [family].
  static const String familyName = 'family';
}
