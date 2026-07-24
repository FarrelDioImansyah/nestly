import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

/// A reusable, styled text field for authentication screens.
///
/// Wraps [TextFormField] with Nestly's design system tokens to ensure
/// consistent appearance across [LoginPage], [RegisterPage], and
/// [ForgotPasswordPage].
class AuthTextField extends StatefulWidget {
  /// Creates an [AuthTextField].
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.isPassword = false,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofillHints,
    this.enabled = true,
    this.onChanged,
  });

  /// Controls the text being edited.
  final TextEditingController controller;

  /// The label text shown above the field.
  final String label;

  /// Optional hint text shown when the field is empty.
  final String? hint;

  /// Icon displayed on the left inside the field.
  final IconData? prefixIcon;

  /// Whether this field is for a password (shows toggle icon).
  final bool isPassword;

  /// Validation function following Flutter's FormField contract.
  final String? Function(String?)? validator;

  /// The keyboard type to show (defaults to text).
  final TextInputType? keyboardType;

  /// What happens when the user presses the keyboard action button.
  final TextInputAction? textInputAction;

  /// Callback when the user submits the field.
  final ValueChanged<String>? onFieldSubmitted;

  /// Autofill hints for this field (improves UX on iOS/Android).
  final Iterable<String>? autofillHints;

  /// Whether the field is editable.
  final bool enabled;

  /// Callback invoked on every text change.
  final ValueChanged<String>? onChanged;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Label ────────────────────────────────────────────────────────────
        Text(
          widget.label,
          style: texts.labelLarge?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // ── Text Form Field ───────────────────────────────────────────────────
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword && _obscureText,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          autofillHints: widget.autofillHints,
          enabled: widget.enabled,
          validator: widget.validator,
          onChanged: widget.onChanged,
          style: texts.bodyLarge?.copyWith(color: colors.onSurface),
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon,
                    color: colors.onSurfaceVariant, size: 20)
                : null,
            suffixIcon: widget.isPassword
                ? GestureDetector(
                    onTap: () =>
                        setState(() => _obscureText = !_obscureText),
                    child: Icon(
                      _obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: colors.onSurfaceVariant,
                      size: 20,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
