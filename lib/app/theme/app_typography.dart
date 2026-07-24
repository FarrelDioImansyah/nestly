import 'package:flutter/material.dart';

/// Nestly's typography system built on Material Design 3's type scale.
///
/// Uses the **Inter** font family for a clean, modern, and highly legible UI.
/// Font weights follow MD3 conventions — Display/Headline use regular/medium,
/// Title uses medium/semibold, and Label/Body use regular/medium.
///
/// To activate Inter, add `google_fonts` or include the font files in assets.
/// For now, the system font is used as a fallback with Inter as the first choice.
class AppTypography {
  const AppTypography._();

  /// The primary font family for the application.
  static const String fontFamily = 'Inter';

  /// Fallback font families if Inter is unavailable.
  static const List<String> fontFamilyFallback = [
    'SF Pro Display',   // iOS system font
    'Roboto',           // Android system font
  ];

  /// Builds the complete [TextTheme] used by [AppTheme].
  static TextTheme buildTextTheme({bool isDark = false}) {
    final Color primaryTextColor =
        isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final Color secondaryTextColor =
        isDark ? const Color(0xFFE5E7EB) : const Color(0xFF374151);
    final Color tertiaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return TextTheme(
      // ── Display ───────────────────────────────────────────────────────────
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        color: primaryTextColor,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 45,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 36,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),

      // ── Headline ──────────────────────────────────────────────────────────
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),

      // ── Title ─────────────────────────────────────────────────────────────
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: primaryTextColor,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: secondaryTextColor,
      ),

      // ── Body ──────────────────────────────────────────────────────────────
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        color: secondaryTextColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: secondaryTextColor,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: tertiaryTextColor,
      ),

      // ── Label ─────────────────────────────────────────────────────────────
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: primaryTextColor,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: secondaryTextColor,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: tertiaryTextColor,
      ),
    );
  }
}
