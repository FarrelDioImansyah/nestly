import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/logger.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../data/datasources/transaction_remote_data_source.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/transaction_usecases.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';

part 'transaction_providers.g.dart';

// ── Data Sources & Repositories ─────────────────────────────────────────────

@riverpod
TransactionRemoteDataSource transactionRemoteDataSource(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return TransactionRemoteDataSource(client);
}

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  final remoteDataSource = ref.watch(transactionRemoteDataSourceProvider);
  return TransactionRepositoryImpl(remoteDataSource);
}

// ── Use Cases ───────────────────────────────────────────────────────────────

@riverpod
GetCategoriesUseCase getCategoriesUseCase(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return GetCategoriesUseCase(repository);
}

@riverpod
CreateTransactionUseCase createTransactionUseCase(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return CreateTransactionUseCase(repository);
}

@riverpod
UpdateTransactionUseCase updateTransactionUseCase(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return UpdateTransactionUseCase(repository);
}

@riverpod
DeleteTransactionUseCase deleteTransactionUseCase(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return DeleteTransactionUseCase(repository);
}

// ── State Providers ─────────────────────────────────────────────────────────

/// Fetches categories for the currently active workspace.
@riverpod
Future<List<CategoryModel>> workspaceCategories(Ref ref) async {
  final workspaceId = ref.watch(activeWorkspaceIdProvider);
  if (workspaceId == null) {
    return [];
  }

  final useCase = ref.watch(getCategoriesUseCaseProvider);
  final result = await useCase.execute(workspaceId);

  return result.when(
    success: (categories) {
      AppLogger.debug('Fetched ${categories.length} categories for workspace $workspaceId', tag: 'CATEGORIES');
      return categories;
    },
    failure: (error) {
      AppLogger.error('Failed to fetch categories: ${error.message}', tag: 'CATEGORIES');
      throw error;
    },
  );
}

/// Controller for creating, updating, and deleting transactions.
@riverpod
class TransactionController extends _$TransactionController {
  @override
  FutureOr<void> build() {}

  /// Creates a transaction and invalidates dashboard summary.
  Future<void> createTransaction(TransactionModel transaction) async {
    state = const AsyncLoading();
    final useCase = ref.read(createTransactionUseCaseProvider);
    final result = await useCase.execute(transaction);

    result.when(
      success: (_) {
        state = const AsyncData(null);
        ref.invalidate(dashboardSummaryProvider); // Refresh dashboard
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Updates a transaction and invalidates dashboard summary.
  Future<void> updateTransaction(TransactionModel transaction) async {
    state = const AsyncLoading();
    final useCase = ref.read(updateTransactionUseCaseProvider);
    final result = await useCase.execute(transaction);

    result.when(
      success: (_) {
        state = const AsyncData(null);
        ref.invalidate(dashboardSummaryProvider); // Refresh dashboard
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Deletes a transaction and invalidates dashboard summary.
  Future<void> deleteTransaction(String id) async {
    state = const AsyncLoading();
    final useCase = ref.read(deleteTransactionUseCaseProvider);
    final result = await useCase.execute(id);

    result.when(
      success: (_) {
        state = const AsyncData(null);
        ref.invalidate(dashboardSummaryProvider); // Refresh dashboard
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
      },
    );
  }
}
