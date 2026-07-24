import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/snackbar_utils.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../domain/validators/transaction_validator.dart';
import '../providers/transaction_providers.dart';

/// Form for adding or editing a transaction.
class AddTransactionPage extends ConsumerStatefulWidget {
  /// Creates an [AddTransactionPage].
  /// If [transaction] is provided, the page switches to Edit mode.
  const AddTransactionPage({super.key, this.transaction});

  final TransactionModel? transaction;

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  String _type = 'expense';
  DateTime _selectedDate = DateTime.now();
  CategoryModel? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _type = widget.transaction!.type;
      _amountController.text = widget.transaction!.amount.toInt().toString();
      _noteController.text = widget.transaction!.note ?? '';
      _selectedDate = widget.transaction!.transactionDate;
      // Category selection is handled once categories are loaded.
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    
    final workspaceId = ref.read(activeWorkspaceIdProvider);
    final user = ref.read(currentUserProvider);

    if (workspaceId == null || user == null) {
      SnackbarUtils.showError(context, 'Missing workspace or user context.');
      return;
    }

    final amount = double.parse(_amountController.text.replaceAll(RegExp(r'[^0-9.]'), ''));
    
    final transaction = TransactionModel(
      id: widget.transaction?.id ?? '', // empty for new
      workspaceId: workspaceId,
      userId: user.id,
      categoryId: _selectedCategory?.id,
      type: _type,
      amount: amount,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      transactionDate: _selectedDate,
      createdAt: widget.transaction?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.transaction == null) {
      ref.read(transactionControllerProvider.notifier).createTransaction(transaction);
    } else {
      ref.read(transactionControllerProvider.notifier).updateTransaction(transaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(workspaceCategoriesProvider);
    final controllerState = ref.watch(transactionControllerProvider);
    
    // Listen to controller state to pop on success or show error
    ref.listen<AsyncValue<void>>(
      transactionControllerProvider,
      (previous, next) {
        if (next.hasError && !next.isLoading) {
          SnackbarUtils.showError(context, next.error.toString());
        } else if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
          context.pop();
        }
      },
    );

    final isEditing = widget.transaction != null;
    final isLoading = controllerState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text('Failed to load categories:\n$error', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        data: (categories) {
          // Pre-select category if editing and categories are loaded
          if (isEditing && _selectedCategory == null) {
            try {
              _selectedCategory = categories.firstWhere((c) => c.id == widget.transaction!.categoryId);
            } catch (_) {}
          }

          // Filter categories by selected type
          final filteredCategories = categories.where((c) => c.type == _type).toList();

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                // ── Type Toggle ───────────────────────────────────────────────
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'expense', label: Text('Expense'), icon: Icon(Icons.arrow_upward)),
                    ButtonSegment(value: 'income', label: Text('Income'), icon: Icon(Icons.arrow_downward)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _type = newSelection.first;
                      _selectedCategory = null; // Reset category on type change
                    });
                  },
                ),
                const SizedBox(height: 24),

                // ── Amount ──────────────────────────────────────────────────
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount (Rp)',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                  validator: TransactionValidator.validateAmount,
                ),
                const SizedBox(height: 16),

                // ── Category ────────────────────────────────────────────────
                // Debug: print category count to console
                // ignore: avoid_print
                Builder(builder: (ctx) {
                  // ignore: avoid_print
                  print('DEBUG categories total=${categories.length} filtered=${filteredCategories.length} type=$_type');
                  return const SizedBox.shrink();
                }),
                DropdownButtonFormField<CategoryModel>(
                  value: filteredCategories.contains(_selectedCategory) ? _selectedCategory : null,
                  hint: Text(
                    filteredCategories.isEmpty
                        ? 'No categories (total: ${categories.length})'
                        : 'Select Category',
                    style: TextStyle(
                      color: filteredCategories.isEmpty ? Colors.red[300] : null,
                      fontSize: 13,
                    ),
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category),
                    border: OutlineInputBorder(),
                  ),
                  items: filteredCategories.isEmpty
                      ? [
                          const DropdownMenuItem<CategoryModel>(
                            enabled: false,
                            child: Text('No categories available',
                                style: TextStyle(color: Colors.grey)),
                          )
                        ]
                      : filteredCategories.map((cat) {
                          return DropdownMenuItem<CategoryModel>(
                            value: cat,
                            child: Text(cat.name),
                          );
                        }).toList(),
                  onChanged: filteredCategories.isEmpty
                      ? null
                      : (val) => setState(() => _selectedCategory = val),
                  validator: (_) =>
                      filteredCategories.isEmpty
                          ? null
                          : TransactionValidator.validateCategory(_selectedCategory?.id),
                ),
                const SizedBox(height: 16),

                // ── Date ────────────────────────────────────────────────────
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Note ────────────────────────────────────────────────────
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 32),

                // ── Save Button ─────────────────────────────────────────────
                ElevatedButton(
                  onPressed: isLoading ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Save Changes' : 'Add Transaction'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
