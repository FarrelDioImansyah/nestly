import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/account/presentation/pages/account_page.dart';
import '../../features/authentication/presentation/pages/forgot_password_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/register_page.dart';
import '../../features/authentication/presentation/pages/splash_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/pages/main_wrapper_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/transaction/presentation/pages/add_transaction_page.dart';
import '../../features/workspace/presentation/pages/family_members_page.dart';
import '../../shared/models/transaction_model.dart';
import '../../shared/providers/auth_state_provider.dart';
import 'app_routes.dart';

part 'app_router.g.dart';

/// The application's GoRouter instance, provided via Riverpod.
///
/// The router is aware of authentication state via [authStateProvider].
/// It uses GoRouter's [redirect] mechanism to enforce route guards.
///
/// To regenerate: `dart run build_runner build`
@riverpod
GoRouter appRouter(Ref ref) {
  /// Whether the current user is authenticated.
  /// Listens to [authStateProvider] and refreshes the router when it changes.
  final ValueNotifier<AsyncValue<bool>> authStateNotifier = ValueNotifier(const AsyncLoading());

  ref.listen<AsyncValue<bool>>(authStateProvider, (_, state) {
    authStateNotifier.value = state;
  });

  ref.onDispose(authStateNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authStateNotifier,
    debugLogDiagnostics: true,

    // ── Auth Guard ──────────────────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authStateNotifier.value;
      final String location = state.matchedLocation;

      // If auth state is still loading, force splash screen
      if (authState.isLoading || !authState.hasValue) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final bool authenticated = authState.valueOrNull ?? false;

      // Pages that do not require authentication.
      final bool isPublicRoute =
          location == AppRoutes.login || location == AppRoutes.register || location == AppRoutes.forgotPassword;

      // If on splash screen and loading is done, redirect based on auth status
      if (location == AppRoutes.splash) {
        return authenticated ? AppRoutes.dashboard : AppRoutes.login;
      }

      // Redirect unauthenticated users away from protected routes.
      if (!authenticated && !isPublicRoute) {
        return AppRoutes.login;
      }

      // Redirect authenticated users away from auth pages.
      if (authenticated && isPublicRoute) {
        return AppRoutes.dashboard;
      }

      // No redirect needed.
      return null;
    },

    // ── Routes ──────────────────────────────────────────────────────────────
    routes: [
      // Splash — initial route, accessible always
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashPage(),
      ),

      // ── Authentication ────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // ── Main App Shell (Bottom Navigation) ────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapperPage(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          // Branch 1: Statistics
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.statistics,
                name: AppRoutes.statisticsName,
                builder: (context, state) => const StatisticsPage(),
              ),
            ],
          ),
          // Branch 2: Account
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                name: AppRoutes.accountName,
                builder: (context, state) => const AccountPage(),
              ),
            ],
          ),
        ],
      ),

      // ── Transactions (auth-guarded, outside shell to cover bottom nav)
      GoRoute(
        path: AppRoutes.addTransaction,
        name: AppRoutes.addTransactionName,
        builder: (context, state) {
          final transaction = state.extra as TransactionModel?;
          return AddTransactionPage(transaction: transaction);
        },
      ),
      // ── Family Management (auth-guarded)
      GoRoute(
        path: AppRoutes.family,
        name: AppRoutes.familyName,
        builder: (context, state) => const FamilyMembersPage(),
      ),
    ],

    // ── Error Page ──────────────────────────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.message ?? 'The requested page does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}
