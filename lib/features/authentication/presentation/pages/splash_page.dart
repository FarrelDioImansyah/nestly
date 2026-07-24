import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../shared/providers/auth_state_provider.dart';

/// Splash screen shown at app launch while session state is determined.
///
/// Watches [authStateProvider]:
/// - While loading → shows branded splash animation
/// - Authenticated → GoRouter redirects to [AppRoutes.dashboard]
/// - Unauthenticated → GoRouter redirects to [AppRoutes.login]
///
/// Navigation is handled by GoRouter's redirect logic in [AppRouter],
/// NOT from within this page.
class SplashPage extends ConsumerWidget {
  /// Creates a [SplashPage].
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch auth state — GoRouter's refreshListenable triggers redirect
    // when this changes from loading to a value.
    ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Logo ────────────────────────────────────────────────────
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 52,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // ── App Name ─────────────────────────────────────────────────
              Text(
                'Nestly',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
              ),

              const SizedBox(height: 8),

              // ── Tagline ───────────────────────────────────────────────────
              Text(
                'Your personal finance companion',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
              ),

              const SizedBox(height: 64),

              // ── Loading Indicator ─────────────────────────────────────────
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
