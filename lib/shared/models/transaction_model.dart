import 'package:freezed_annotation/freezed_annotation.dart';

import 'category_model.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

@freezed
abstract class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required String id,
    @JsonKey(name: 'workspace_id') required String workspaceId,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'category_id') String? categoryId,
    required String type,
    required double amount,
    String? note,
    @JsonKey(name: 'transaction_date') required DateTime transactionDate,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    // The joined category from Supabase
    @JsonKey(name: 'categories') CategoryModel? category,
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
}
