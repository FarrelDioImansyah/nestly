import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/entities/register_params.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_state.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_text_field.dart';

/// Registration screen for Nestly.
///
/// Fields: Full Name, Email, Password, Confirm Password.
/// On success, Supabase creates the auth account and the data source
/// initializes: profile, personal workspace, workspace membership,
/// and default categories.
class RegisterPage extends ConsumerStatefulWidget {
  /// Creates a [RegisterPage].
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).register(
          RegisterParams(
            fullName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  // ── Header ───────────────────────────────────────────
                  _buildHeader(context, colors, texts),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Form Card ────────────────────────────────────────
                  _buildFormCard(context, authState, colors, texts, isDark),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Login Prompt ─────────────────────────────────────
                  _buildLoginPrompt(context, authState, colors, texts),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colors, TextTheme texts) {
    return Column(
      children: [
        Text(
          'Create your account',
          style: texts.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Start managing your finances with Nestly',
          style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFormCard(BuildContext context, AuthState authState,
      ColorScheme colors, TextTheme texts, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.outlineDark : AppColors.outline,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Error Banner ──────────────────────────────────────────
              if (authState.hasError) ...[
                AuthErrorBanner(
                  message: authState.error!,
                  onDismiss: () =>
                      ref.read(authControllerProvider.notifier).clearError(),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // ── Full Name ─────────────────────────────────────────────
              AuthTextField(
                controller: _nameController,
                label: 'Full name',
                hint: 'Your full name',
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                enabled: !authState.isLoading,
                validator: FormValidators.validateFullName,
                onChanged: (_) {
                  if (authState.hasError) {
                    ref.read(authControllerProvider.notifier).clearError();
                  }
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Email ─────────────────────────────────────────────────
              AuthTextField(
                controller: _emailController,
                label: 'Email address',
                hint: 'you@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                enabled: !authState.isLoading,
                validator: FormValidators.validateEmail,
                onChanged: (_) {
                  if (authState.hasError) {
                    ref.read(authControllerProvider.notifier).clearError();
                  }
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Password ──────────────────────────────────────────────
              AuthTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Min. 8 characters with A-z, 0-9',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !authState.isLoading,
                validator: FormValidators.validatePassword,
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Confirm Password ──────────────────────────────────────
              AuthTextField(
                controller: _confirmPasswordController,
                label: 'Confirm password',
                hint: 'Re-enter your password',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !authState.isLoading,
                validator: (v) => FormValidators.validateConfirmPassword(
                  v,
                  _passwordController.text,
                ),
                onFieldSubmitted: (_) => _onRegister(),
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Password Requirements Hint ────────────────────────────
              _buildPasswordHints(colors, texts),

              const SizedBox(height: AppSpacing.lg),

              // ── Create Account Button ─────────────────────────────────
              AuthPrimaryButton(
                label: 'Create Account',
                isLoading: authState.isLoading,
                onPressed: _onRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordHints(ColorScheme colors, TextTheme texts) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password requirements:',
            style: texts.labelSmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          ...[
            'At least 8 characters',
            'One uppercase letter (A-Z)',
            'One lowercase letter (a-z)',
            'One number (0-9)',
          ].map(
            (req) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      size: 14, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(req,
                      style: texts.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context, AuthState authState,
      ColorScheme colors, TextTheme texts) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        GestureDetector(
          onTap: authState.isLoading ? null : () => context.go(AppRoutes.login),
          child: Text(
            'Sign in',
            style: texts.bodyMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
