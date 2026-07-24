import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/snackbar_utils.dart';
import '../providers/transaction_providers.dart';

/// A dialog to confirm deleting a transaction.
class DeleteTransactionDialog extends ConsumerWidget {
  /// Creates a [DeleteTransactionDialog].
  const DeleteTransactionDialog({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controllerState = ref.watch(transactionControllerProvider);

    // Listen for success or error to close the dialog appropriately
    ref.listen<AsyncValue<void>>(
      transactionControllerProvider,
      (previous, next) {
        if (next.hasError && !next.isLoading) {
          context.pop(); // Close dialog on error
          SnackbarUtils.showError(context, next.error.toString());
        } else if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
          context.pop(); // Close dialog on success
        }
      },
    );

    return AlertDialog(
      title: const Text('Delete Transaction'),
      content: const Text('Are you sure you want to delete this transaction? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: controllerState.isLoading ? null : () => context.pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: controllerState.isLoading
              ? null
              : () {
                  ref.read(transactionControllerProvider.notifier).deleteTransaction(transactionId);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: controllerState.isLoading
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Delete'),
        ),
      ],
    );
  }
}
