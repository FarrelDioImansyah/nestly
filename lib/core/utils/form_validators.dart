/// Form field validators for Nestly authentication screens.
///
/// All validators follow Flutter's [FormField] validator contract:
/// return `null` if valid, or an error [String] if invalid.
class FormValidators {
  const FormValidators._();

  // ── Email ─────────────────────────────────────────────────────────────────

  /// Validates an email address.
  ///
  /// Returns `null` if the value is a valid email, otherwise an error message.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final bool isValid = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(value.trim());
    if (!isValid) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // ── Password ──────────────────────────────────────────────────────────────

  /// Validates a password for sign-up (strong password requirements).
  ///
  /// Requirements:
  /// - At least 8 characters
  /// - Contains at least one uppercase letter
  /// - Contains at least one lowercase letter
  /// - Contains at least one digit
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  /// Validates a password for sign-in (only checks that it is not empty).
  ///
  /// For login, we do not enforce complexity — the server handles that.
  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  // ── Confirm Password ──────────────────────────────────────────────────────

  /// Validates that [value] matches [password].
  ///
  /// Used for the "Confirm Password" field on the register screen.
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  // ── Full Name ─────────────────────────────────────────────────────────────

  /// Validates a full name field.
  ///
  /// Requirements:
  /// - Not empty
  /// - At least 2 characters
  /// - Maximum 50 characters
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Name must not exceed 50 characters';
    }
    return null;
  }

  // ── Generic Required ──────────────────────────────────────────────────────

  /// Validates that a field is not empty.
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }
}
