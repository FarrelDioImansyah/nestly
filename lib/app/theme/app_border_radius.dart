import 'package:flutter/material.dart';

/// Standardized border radius values for Nestly's component design.
///
/// Follows Material Design 3's shape system with consistent rounding
/// that gives the app a modern, friendly feel.
class AppBorderRadius {
  const AppBorderRadius._();

  // ── Radius Values ─────────────────────────────────────────────────────────

  /// 4px — Subtle rounding for small chips, badges.
  static const double xs = 4.0;

  /// 8px — Input fields, small buttons.
  static const double sm = 8.0;

  /// 12px — Cards, standard components.
  static const double md = 12.0;

  /// 16px — Dialogs, larger cards.
  static const double lg = 16.0;

  /// 24px — Bottom sheets, modals.
  static const double xl = 24.0;

  /// 32px — FAB, pill-shaped elements.
  static const double xxl = 32.0;

  /// Fully circular — avatar images, icon buttons.
  static const double full = 999.0;

  // ── BorderRadius Objects ──────────────────────────────────────────────────

  /// Radius for small elements: chips, tags.
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));

  /// Radius for form inputs and small buttons.
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));

  /// Radius for standard cards and containers.
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));

  /// Radius for dialogs and bottom sheets.
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));

  /// Radius for modals and large overlay surfaces.
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));

  /// Radius for FABs and pill-shaped buttons.
  static const BorderRadius radiusXxl = BorderRadius.all(Radius.circular(xxl));

  /// Fully circular — for avatars and icon-only buttons.
  static const BorderRadius radiusFull =
      BorderRadius.all(Radius.circular(full));

  // ── Semantic Aliases ──────────────────────────────────────────────────────

  /// Border radius for card components.
  static const BorderRadius card = radiusMd;

  /// Border radius for text input fields.
  static const BorderRadius input = radiusSm;

  /// Border radius for primary/secondary buttons.
  static const BorderRadius button = radiusSm;

  /// Border radius for bottom sheets and modals.
  static const BorderRadius bottomSheet = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );

  /// Border radius for dialogs.
  static const BorderRadius dialog = radiusLg;
}
