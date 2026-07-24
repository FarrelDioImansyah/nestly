import 'package:flutter/material.dart';

/// Standardized spacing values for Nestly's layout system.
///
/// Based on a 4px base grid, ensuring visual rhythm and consistency
/// across all screens and components.
///
/// Usage:
/// ```dart
/// Padding(
///   padding: EdgeInsets.all(AppSpacing.md),
/// )
/// ```
class AppSpacing {
  const AppSpacing._();

  /// 2px — Used for micro-spacing inside dense components.
  static const double xxs = 2.0;

  /// 4px — Tightest spacing between related inline elements.
  static const double xs = 4.0;

  /// 8px — Internal component padding, icon gaps.
  static const double sm = 8.0;

  /// 12px — Small padding inside cards, list items.
  static const double md12 = 12.0;

  /// 16px — Standard padding, the most commonly used value.
  static const double md = 16.0;

  /// 20px — Slightly more spacious sections.
  static const double md20 = 20.0;

  /// 24px — Large section spacing, card content padding.
  static const double lg = 24.0;

  /// 32px — Section separators, generous vertical rhythm.
  static const double xl = 32.0;

  /// 40px — Large gaps between major sections.
  static const double xl40 = 40.0;

  /// 48px — Hero section padding, large top margins.
  static const double xxl = 48.0;

  /// 64px — Maximum spacing, used sparingly.
  static const double xxxl = 64.0;

  // ── Semantic Aliases ──────────────────────────────────────────────────────

  /// Standard page horizontal padding.
  static const double pagePaddingH = md;

  /// Standard page vertical padding.
  static const double pagePaddingV = lg;

  /// Card internal padding.
  static const double cardPadding = md;

  /// Spacing between list items.
  static const double listItemSpacing = sm;

  /// Spacing between form fields.
  static const double formFieldSpacing = md;

  // ── EdgeInsets Presets ────────────────────────────────────────────────────

  /// Standard page padding — horizontal [md], vertical [lg].
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pagePaddingH,
    vertical: pagePaddingV,
  );

  /// Card padding — all sides [md].
  static const EdgeInsets cardEdgeInsets = EdgeInsets.all(cardPadding);

  /// Screen horizontal padding only.
  static const EdgeInsets horizontalPadding = EdgeInsets.symmetric(
    horizontal: pagePaddingH,
  );
}
