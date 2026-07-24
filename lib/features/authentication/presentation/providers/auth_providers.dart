import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../../../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../../../features/authentication/domain/repositories/auth_repository.dart';
import '../../../../features/authentication/domain/usecases/login_use_case.dart';
import '../../../../features/authentication/domain/usecases/logout_use_case.dart';
import '../../../../features/authentication/domain/usecases/register_use_case.dart';
import '../../../../features/authentication/domain/usecases/reset_password_use_case.dart';
import '../../../../shared/providers/supabase_provider.dart';

part 'auth_providers.g.dart';

// ── Data Source ───────────────────────────────────────────────────────────────

/// Provides the [AuthRemoteDataSource] singleton.
@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  return AuthRemoteDataSource(ref.watch(supabaseClientProvider));
}

// ── Repository ────────────────────────────────────────────────────────────────

/// Provides the [AuthRepository] concrete implementation.
@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
}

// ── Use Cases ─────────────────────────────────────────────────────────────────

/// Provides the [LoginUseCase].
@riverpod
LoginUseCase loginUseCase(Ref ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
}

/// Provides the [RegisterUseCase].
@riverpod
RegisterUseCase registerUseCase(Ref ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
}

/// Provides the [ResetPasswordUseCase].
@riverpod
ResetPasswordUseCase resetPasswordUseCase(Ref ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
}

/// Provides the [LogoutUseCase].
@riverpod
LogoutUseCase logoutUseCase(Ref ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
}
