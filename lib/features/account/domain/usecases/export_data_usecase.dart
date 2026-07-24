import 'package:csv/csv.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/result.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';

class ExportDataUseCase {
  const ExportDataUseCase(this._repository);
  final TransactionRepository _repository;

  Future<Result<String, AppException>> execute(String workspaceId) async {
    final result = await _repository.getAllTransactions(workspaceId);

    if (result.isFailure) {
      return Result.failure(result.errorOrNull!);
    }

    final transactions = result.valueOrNull!;

    // Create CSV header
    final List<List<dynamic>> rows = [];
    rows.add([
      'Date',
      'Type',
      'Category',
      'Amount',
      'Note',
    ]);

    // Add transaction rows
    for (final t in transactions) {
      rows.add([
        t.transactionDate.toIso8601String().split('T').first,
        t.type,
        t.category?.name ?? 'Uncategorized',
        t.amount,
        t.note ?? '',
      ]);
    }

    try {
      final String csvData = Csv().encode(rows);
      return Result.success(csvData);
    } catch (e) {
      return const Result.failure(
        AppException(message: 'Failed to generate CSV data.', code: 'CSV_ERROR'),
      );
    }
  }
}
