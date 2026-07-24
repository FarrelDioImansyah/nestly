import 'package:flutter/material.dart';

/// A reusable error display widget for async state failures.
///
/// Shown when a [AsyncValue.error] state is encountered in a provider.
/// Optionally displays a retry button.
class AppErrorWidget extends StatelessWidget {
  /// Creates an [AppErrorWidget].
  ///
  /// [message] is the error description shown to the user.
  /// [onRetry] is an optional callback to trigger a data reload.
  const AppErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  /// The error message displayed to the user.
  final String message;

  /// An optional callback invoked when the user taps "Retry".
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme texts = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: colors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: texts.titleMedium?.copyWith(color: colors.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: texts.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
