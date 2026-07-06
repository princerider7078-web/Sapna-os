/// Riverpod providers for the auth feature.
///
/// One-stop file for all auth-related providers. UI imports from here only.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_config.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/session/session_manager.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/restore_session_usecase.dart';
import 'auth_state.dart';

/// Single Supabase client for the whole app.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!SupabaseConfig.isReady) {
    throw StateError(
      'SupabaseConfig not ready. Check .env (see .env.example).',
    );
  }
  return SupabaseClient(
    SupabaseConfig.url,
    SupabaseConfig.anonKey,
  );
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final sessionManagerProvider = Provider<SessionManager>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final storage = ref.watch(secureStorageProvider);
  return SessionManager(auth: client.auth, secureStorage: storage);
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthRemoteDataSource(client);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
    sessionManager: ref.watch(sessionManagerProvider),
  );
});

// --- Usecases ---

final loginUsecaseProvider = Provider<LoginUsecase>((ref) {
  return LoginUsecase(ref.watch(authRepositoryProvider));
});

final registerUsecaseProvider = Provider<RegisterUsecase>((ref) {
  return RegisterUsecase(ref.watch(authRepositoryProvider));
});

final logoutUsecaseProvider = Provider<LogoutUsecase>((ref) {
  return LogoutUsecase(ref.watch(authRepositoryProvider));
});

final forgotPasswordUsecaseProvider = Provider<ForgotPasswordUsecase>((ref) {
  return ForgotPasswordUsecase(ref.watch(authRepositoryProvider));
});

final restoreSessionUsecaseProvider = Provider<RestoreSessionUsecase>((ref) {
  return RestoreSessionUsecase(ref.watch(authRepositoryProvider));
});

// --- Auth state notifier ---

final authStateProvider =
    NotifierProvider<AuthStateNotifier, AuthState>(AuthStateNotifier.new);
