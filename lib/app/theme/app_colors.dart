import 'package:flutter/material.dart';

/// Nestly's brand color palette.
///
/// All colors are defined as static constants to ensure consistency
/// across the entire application. Use [AppColors] instead of hard-coded
/// hex values anywhere in the UI layer.
///
/// Brand Identity:
/// - Primary: Emerald Green — growth, balance, wealth
/// - Secondary: Teal — trust, clarity, calm
class AppColors {
  const AppColors._();

  // ── Primary — Emerald Green ───────────────────────────────────────────────

  /// The primary brand color: Emerald Green.
  static const Color primary = Color(0xFF10B981);

  /// Lighter variant of primary for containers and backgrounds.
  static const Color primaryLight = Color(0xFF34D399);

  /// Darker variant of primary for pressed/hover states.
  static const Color primaryDark = Color(0xFF059669);

  /// Container color that pairs with [primary] text/icons.
  static const Color primaryContainer = Color(0xFFD1FAE5);

  /// Text/icon color displayed on top of [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Text/icon color displayed on top of [primaryContainer].
  static const Color onPrimaryContainer = Color(0xFF065F46);

  // ── Secondary — Teal ─────────────────────────────────────────────────────

  /// The secondary brand color: Teal.
  static const Color secondary = Color(0xFF14B8A6);

  /// Lighter variant of secondary.
  static const Color secondaryLight = Color(0xFF2DD4BF);

  /// Darker variant of secondary.
  static const Color secondaryDark = Color(0xFF0D9488);

  /// Container color that pairs with [secondary] text/icons.
  static const Color secondaryContainer = Color(0xFFCCFBF1);

  /// Text/icon color displayed on top of [secondary].
  static const Color onSecondary = Color(0xFFFFFFFF);

  /// Text/icon color displayed on top of [secondaryContainer].
  static const Color onSecondaryContainer = Color(0xFF134E4A);

  // ── Neutral — Light Theme ─────────────────────────────────────────────────

  /// Main background color (light theme).
  static const Color background = Color(0xFFFFFFFF);

  /// Surface color for cards, sheets (light theme).
  static const Color surface = Color(0xFFF9FAFB);

  /// Elevated surface (e.g., dialogs, drawers).
  static const Color surfaceVariant = Color(0xFFF3F4F6);

  /// Border / outline color (light theme).
  static const Color outline = Color(0xFFE5E7EB);

  /// Primary text color (light theme).
  static const Color onBackground = Color(0xFF111827);

  /// Secondary text color (light theme).
  static const Color onSurface = Color(0xFF374151);

  /// Tertiary / hint text color.
  static const Color onSurfaceVariant = Color(0xFF6B7280);

  // ── Neutral — Dark Theme ──────────────────────────────────────────────────

  /// Main background color (dark theme).
  static const Color backgroundDark = Color(0xFF0F1117);

  /// Surface color for cards, sheets (dark theme).
  static const Color surfaceDark = Color(0xFF1A1D27);

  /// Elevated surface (dark theme).
  static const Color surfaceVariantDark = Color(0xFF252836);

  /// Border / outline color (dark theme).
  static const Color outlineDark = Color(0xFF374151);

  /// Primary text color (dark theme).
  static const Color onBackgroundDark = Color(0xFFF9FAFB);

  /// Secondary text color (dark theme).
  static const Color onSurfaceDark = Color(0xFFE5E7EB);

  /// Tertiary / hint text color (dark theme).
  static const Color onSurfaceVariantDark = Color(0xFF9CA3AF);

  // ── Semantic ──────────────────────────────────────────────────────────────

  /// Error color — destructive actions, validation failures.
  static const Color error = Color(0xFFEF4444);

  /// Error container background.
  static const Color errorContainer = Color(0xFFFEE2E2);

  /// Text/icon color on [error].
  static const Color onError = Color(0xFFFFFFFF);

  /// Text/icon color on [errorContainer].
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  /// Success indicator color.
  static const Color success = Color(0xFF22C55E);

  /// Warning indicator color.
  static const Color warning = Color(0xFFF59E0B);

  /// Info indicator color.
  static const Color info = Color(0xFF3B82F6);

  // ── Transaction Specific ──────────────────────────────────────────────────

  /// Color for income transactions.
  static const Color income = Color(0xFF10B981);

  /// Color for expense transactions.
  static const Color expense = Color(0xFFEF4444);
}
