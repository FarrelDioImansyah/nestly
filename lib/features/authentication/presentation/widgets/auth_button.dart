import 'package:flutter/material.dart';

/// A full-width primary button for authentication screens.
///
/// Shows a [CircularProgressIndicator] in place of the label
/// when [isLoading] is `true`.
class AuthPrimaryButton extends StatelessWidget {
  /// Creates an [AuthPrimaryButton].
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  /// The button label text.
  final String label;

  /// Callback when the button is tapped.
  final VoidCallback? onPressed;

  /// Whether the button is in a loading state.
  ///
  /// When `true`, the label is replaced with a loading indicator
  /// and the button cannot be tapped.
  final bool isLoading;

  /// Optional leading icon.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.onPrimary,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[icon!, const SizedBox(width: 8)],
                  Text(label),
                ],
              ),
      ),
    );
  }
}

/// A full-width outlined (secondary) button for authentication screens.
class AuthOutlinedButton extends StatelessWidget {
  /// Creates an [AuthOutlinedButton].
  const AuthOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.primary,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[icon!, const SizedBox(width: 8)],
                  Text(label),
                ],
              ),
      ),
    );
  }
}
