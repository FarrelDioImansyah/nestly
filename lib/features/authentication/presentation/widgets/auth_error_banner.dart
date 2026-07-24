import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Animated error banner displayed at the top of auth screens when an error occurs.
///
/// Slides in from above with a fade animation and displays the error message.
class AuthErrorBanner extends StatelessWidget {
  /// Creates an [AuthErrorBanner].
  const AuthErrorBanner({
    super.key,
    required this.message,
    this.onDismiss,
  });

  /// The error message to display.
  final String message;

  /// Optional callback to dismiss the banner.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onErrorContainer,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            if (onDismiss != null)
              GestureDetector(
                onTap: onDismiss,
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.error,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
