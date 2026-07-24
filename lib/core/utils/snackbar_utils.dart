import 'package:flutter/material.dart';

/// Utility class for displaying consistent [SnackBar] messages.
class SnackbarUtils {
  const SnackbarUtils._();

  static void _show(
    BuildContext context,
    String message, {
    Color backgroundColor = Colors.black87,
    IconData? icon,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  /// Shows a success (green) snackbar.
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, backgroundColor: Colors.green[700]!, icon: Icons.check_circle_outline);
  }

  /// Shows an error (red) snackbar.
  static void showError(BuildContext context, String message) {
    _show(context, message, backgroundColor: Colors.red[700]!, icon: Icons.error_outline);
  }

  /// Shows an informational (grey) snackbar.
  static void showInfo(BuildContext context, String message) {
    _show(context, message, backgroundColor: Colors.blueGrey[700]!, icon: Icons.info_outline);
  }
}
