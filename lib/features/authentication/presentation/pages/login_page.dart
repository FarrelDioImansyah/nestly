import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../services/local_storage/local_storage_service.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_state.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_text_field.dart';

/// Login screen for Nestly.
///
/// Supports:
/// - Email & password sign in
/// - Remember me (saves email to local storage)
/// - Forgot password navigation
/// - Register navigation
/// - Loading & error states
/// - Form validation
class LoginPage extends ConsumerStatefulWidget {
  /// Creates a [LoginPage].
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadSavedEmail();
  }

  void _setupAnimations() {
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    _animController.forward();
  }

  Future<void> _loadSavedEmail() async {
    try {
      final storage = ref.read(localStorageServiceProvider);
      final saved = storage.getString('remember_email');
      final rememberMe = storage.getBool('remember_me') ?? false;
      if (rememberMe && saved != null) {
        _emailController.text = saved;
        setState(() => _rememberMe = true);
      }
    } catch (_) {
      // LocalStorage not initialized — ignore
    }
  }

  Future<void> _saveRememberMe() async {
    try {
      final storage = ref.read(localStorageServiceProvider);
      if (_rememberMe) {
        await storage.setString('remember_email', _emailController.text.trim());
        await storage.setBool('remember_me', true);
      } else {
        await storage.remove('remember_email');
        await storage.setBool('remember_me', false);
      }
    } catch (_) {
      // LocalStorage not initialized — ignore
    }
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await _saveRememberMe();
    await ref.read(authControllerProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xl),

                  // ── Header ─────────────────────────────────────────────
                  _buildHeader(context, colors, texts),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Form Card ──────────────────────────────────────────
                  _buildFormCard(context, authState, colors, texts, isDark),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Register Prompt ────────────────────────────────────
                  _buildRegisterPrompt(context, authState, colors, texts),

                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, ColorScheme colors, TextTheme texts) {
    return Column(
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            size: 40,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        Text(
          'Welcome back',
          style: texts.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: AppSpacing.xs),

        Text(
          'Sign in to your Nestly account',
          style: texts.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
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
              // ── Error Banner ─────────────────────────────────────────
              if (authState.hasError) ...[
                AuthErrorBanner(
                  message: authState.error!,
                  onDismiss: () =>
                      ref.read(authControllerProvider.notifier).clearError(),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // ── Email ────────────────────────────────────────────────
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

              // ── Password ─────────────────────────────────────────────
              AuthTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Enter your password',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !authState.isLoading,
                validator: FormValidators.validateLoginPassword,
                onFieldSubmitted: (_) => _onLogin(),
                onChanged: (_) {
                  if (authState.hasError) {
                    ref.read(authControllerProvider.notifier).clearError();
                  }
                },
              ),

              const SizedBox(height: AppSpacing.sm),

              // ── Remember Me + Forgot Password ─────────────────────────
              Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        setState(() => _rememberMe = !_rememberMe),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (v) =>
                                setState(() => _rememberMe = v ?? false),
                            activeColor: colors.primary,
                            side: BorderSide(
                                color: colors.onSurfaceVariant, width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Remember me',
                          style: texts.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: authState.isLoading
                        ? null
                        : () => context.push(AppRoutes.forgotPassword),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Forgot password?',
                      style: texts.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Login Button ─────────────────────────────────────────
              AuthPrimaryButton(
                label: 'Sign In',
                isLoading: authState.isLoading,
                onPressed: _onLogin,
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Divider ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(child: Divider(color: colors.outline)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm),
                    child: Text(
                      'or',
                      style: texts.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant),
                    ),
                  ),
                  Expanded(child: Divider(color: colors.outline)),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Google Sign In (Architecture Prepared) ─────────────────
              AuthOutlinedButton(
                label: 'Continue with Google',
                onPressed: null, // Not yet implemented
                icon: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.g_mobiledata_rounded, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterPrompt(BuildContext context, AuthState authState,
      ColorScheme colors, TextTheme texts) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        GestureDetector(
          onTap: authState.isLoading
              ? null
              : () => context.go(AppRoutes.register),
          child: Text(
            'Create account',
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
