/// Validation logic for transaction forms.
class TransactionValidator {
  /// Validates the transaction amount.
  /// Must be required, numeric, and positive.
  static String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Amount is required';
    }
    
    // Remove formatting like commas/dots if necessary, assuming raw input for now
    final amount = double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (amount == null) {
      return 'Please enter a valid number';
    }
    
    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }
    
    return null;
  }

  /// Validates that a category is selected.
  static String? validateCategory(String? categoryId) {
    if (categoryId == null || categoryId.trim().isEmpty) {
      return 'Please select a category';
    }
    return null;
  }
}
