import 'package:flutter/material.dart';

/// A reusable full-screen loading indicator.
///
/// Used during async operations (data fetching, authentication, etc.)
/// to block interaction and provide visual feedback.
class AppLoadingIndicator extends StatelessWidget {
  /// Creates an [AppLoadingIndicator].
  ///
  /// [message] is optionally displayed below the spinner.
  const AppLoadingIndicator({super.key, this.message});

  /// An optional message displayed beneath the loading spinner.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
