import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';

/// Remote data source for transaction operations.
class TransactionRemoteDataSource {
  /// Creates a [TransactionRemoteDataSource].
  const TransactionRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Fetches all available categories for a workspace.
  Future<List<CategoryModel>> getCategories(String workspaceId) async {
    final response = await _client
        .from(AppConstants.tableCategories)
        .select()
        .eq('workspace_id', workspaceId)
        .order('name', ascending: true);

    return (response as List).map((e) => CategoryModel.fromJson(e)).toList();
  }

  /// Fetches all transactions for a specific workspace.
  Future<List<TransactionModel>> getAllTransactions(String workspaceId) async {
    final response = await _client
        .from(AppConstants.tableTransactions)
        .select('''
          *,
          ${AppConstants.tableCategories}(*)
        ''')
        .eq('workspace_id', workspaceId)
        .order('transaction_date', ascending: false);

    return (response as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  /// Creates a new transaction.
  Future<TransactionModel> createTransaction(TransactionModel transaction) async {
    final Map<String, dynamic> data = transaction.toJson();
    data.remove('id');
    data.remove('created_at');
    data.remove('updated_at');
    data.remove('categories'); // Remove joined table data before inserting

    final response = await _client
        .from(AppConstants.tableTransactions)
        .insert(data)
        .select('''
          *,
          ${AppConstants.tableCategories}(*)
        ''')
        .single();

    return TransactionModel.fromJson(response);
  }

  /// Updates an existing transaction.
  Future<TransactionModel> updateTransaction(TransactionModel transaction) async {
    final Map<String, dynamic> data = transaction.toJson();
    final String id = data['id'];
    
    data.remove('id');
    data.remove('created_at');
    data.remove('updated_at');
    data.remove('workspace_id');
    data.remove('user_id');
    data.remove('categories'); // Remove joined table data before updating

    // Ensure updated_at is refreshed
    data['updated_at'] = DateTime.now().toIso8601String();

    final response = await _client
        .from(AppConstants.tableTransactions)
        .update(data)
        .eq('id', id)
        .select('''
          *,
          ${AppConstants.tableCategories}(*)
        ''')
        .single();

    return TransactionModel.fromJson(response);
  }

  /// Deletes a transaction by its [id].
  Future<void> deleteTransaction(String id) async {
    await _client.from(AppConstants.tableTransactions).delete().eq('id', id);
  }
}
