import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/constants/env.dart';
import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'services/local_storage/local_storage_service.dart';

/// Application entry point.
///
/// Initialization order:
/// 1. Load environment variables from `.env`
/// 2. Initialize Supabase with the loaded credentials
/// 3. Launch the Flutter app wrapped in [ProviderScope]
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Step 1: Load environment variables ─────────────────────────────────────
  await dotenv.load(fileName: '.env');
  AppLogger.info('Environment variables loaded', tag: 'MAIN');

  // ── Step 2: Initialize Supabase ─────────────────────────────────────────────
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    debug: true, // Set to false in production
  );
  AppLogger.success('Supabase initialized', tag: 'MAIN');

  // ── Step 3: Local Storage ───────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);

  // ── Step 4: Run app ─────────────────────────────────────────────────────────
  runApp(
    // ProviderScope is required by Riverpod — it is the root of the provider tree.
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorage),
      ],
      child: const NestlyApp(),
    ),
  );
}

/// The root widget of the Nestly application.
///
/// A [ConsumerWidget] so it can read the [appRouterProvider] from Riverpod,
/// which enables GoRouter to react to auth state changes.
class NestlyApp extends ConsumerWidget {
  /// Creates the [NestlyApp].
  const NestlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read the GoRouter instance provided by Riverpod.
    // This allows the router to react to auth state via refreshListenable.
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      // ── App Metadata ──────────────────────────────────────────────────────
      title: 'Nestly',
      debugShowCheckedModeBanner: false,

      // ── Routing ───────────────────────────────────────────────────────────
      routerConfig: router,

      // ── Theme ─────────────────────────────────────────────────────────────
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // Respect the device's system theme preference.
      themeMode: ThemeMode.system,
    );
  }
}
