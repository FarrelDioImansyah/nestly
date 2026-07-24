import 'package:flutter/material.dart';

/// Extension methods on [BuildContext] for convenient access to
/// theme, navigation, and media query data.
///
/// Usage:
/// ```dart
/// context.theme          // ThemeData
/// context.colorScheme    // ColorScheme
/// context.textTheme      // TextTheme
/// context.screenWidth    // double
/// context.go('/route')   // Navigation (via GoRouter extension)
/// ```
extension BuildContextExtension on BuildContext {
  // ── Theme Accessors ───────────────────────────────────────────────────────

  /// The current [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// The current [ColorScheme] from the active theme.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// The current [TextTheme] from the active theme.
  TextTheme get textTheme => Theme.of(this).textTheme;

  // ── Media Query Accessors ─────────────────────────────────────────────────

  /// The [MediaQueryData] for the current context.
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// The screen width in logical pixels.
  double get screenWidth => MediaQuery.of(this).size.width;

  /// The screen height in logical pixels.
  double get screenHeight => MediaQuery.of(this).size.height;

  /// The bottom safe area padding (for devices with home indicators).
  double get bottomPadding => MediaQuery.of(this).padding.bottom;

  /// The top safe area padding (for status bars and notches).
  double get topPadding => MediaQuery.of(this).padding.top;

  /// Whether the device is in dark mode.
  bool get isDarkMode =>
      MediaQuery.of(this).platformBrightness == Brightness.dark;

  // ── Snackbar Helpers ──────────────────────────────────────────────────────

  /// Shows a [SnackBar] with the given [message].
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? colorScheme.error : null,
      ),
    );
  }

  /// Shows an error [SnackBar] with the given [message].
  void showErrorSnackBar(String message) =>
      showSnackBar(message, isError: true);
}
