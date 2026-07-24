import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/form_validators.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_state.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_text_field.dart';

/// Forgot password screen.
///
/// Accepts the user's email and triggers a Supabase password reset email.
/// On success, shows a confirmation message instructing the user to
/// check their inbox.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  /// Creates a [ForgotPasswordPage].
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  Future<void> _onSendReset() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(_emailController.text.trim());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState authState = ref.watch(authControllerProvider);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme texts = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: colors.onSurface),
        title: Text(
          'Reset Password',
          style: texts.titleMedium?.copyWith(color: colors.onSurface),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.lg),

                // ── Icon + Title ──────────────────────────────────────────
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.lock_reset_rounded,
                      size: 36,
                      color: colors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                Center(
                  child: Text(
                    'Forgot your password?',
                    style: texts.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                Center(
                  child: Text(
                    "No worries! Enter your email address and we'll send you a link to reset your password.",
                    style: texts.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // ── Success State ─────────────────────────────────────────
                if (authState.emailSent)
                  _buildSuccessBanner(context, colors, texts)
                else ...[
                  // ── Error Banner ────────────────────────────────────────
                  if (authState.hasError) ...[
                    AuthErrorBanner(
                      message: authState.error!,
                      onDismiss: () =>
                          ref.read(authControllerProvider.notifier).clearError(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // ── Form ────────────────────────────────────────────────
                  Form(
                    key: _formKey,
                    child: AuthTextField(
                      controller: _emailController,
                      label: 'Email address',
                      hint: 'you@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      enabled: !authState.isLoading,
                      validator: FormValidators.validateEmail,
                      onFieldSubmitted: (_) => _onSendReset(),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Send Button ─────────────────────────────────────────
                  AuthPrimaryButton(
                    label: 'Send Reset Link',
                    isLoading: authState.isLoading,
                    onPressed: _onSendReset,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // ── Back to Login ───────────────────────────────────────
                  Center(
                    child: TextButton(
                      onPressed: authState.isLoading ? null : () => context.pop(),
                      child: Text(
                        '← Back to Sign In',
                        style: texts.bodyMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessBanner(
      BuildContext context, ColorScheme colors, TextTheme texts) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            size: 48,
            color: colors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Check your email!',
            style: texts.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We sent a password reset link to\n${_emailController.text.trim()}',
            style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthPrimaryButton(
            label: 'Back to Sign In',
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
