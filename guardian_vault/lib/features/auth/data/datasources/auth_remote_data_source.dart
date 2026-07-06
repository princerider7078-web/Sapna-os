/// Remote data source for auth — thin wrapper around Supabase Auth.
///
/// Throws [AppException] subtypes; the repository converts these to [Failure].
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Register a new user.
  ///
  /// Returns the [AuthResponse]. `display_name` is stored in `user_metadata`
  /// so the `handle_new_user` SQL trigger can copy it into `profiles`.
  Future<AuthResponse> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      return await _client.auth.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );
    } on AuthException catch (e) {
      AppLogger.w('AuthRemoteDataSource.register failed', e);
      throw AuthException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('AuthRemoteDataSource.register unknown error', e, st);
      throw UnknownException('Registration failed', e);
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      AppLogger.w('AuthRemoteDataSource.login failed', e);
      throw AuthException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('AuthRemoteDataSource.login unknown error', e, st);
      throw UnknownException('Login failed', e);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      AppLogger.w('AuthRemoteDataSource.resetPassword failed', e);
      throw AuthException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('AuthRemoteDataSource.resetPassword unknown error', e, st);
      throw UnknownException('Password reset failed', e);
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on Object catch (e, st) {
      AppLogger.w('AuthRemoteDataSource.signOut failed', e, st);
      // Best-effort — we still clear local state even if remote fails.
    }
  }

  /// Fetch the `is_admin` flag from the `profiles` table.
  Future<bool> fetchIsAdmin(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select('is_admin')
          .eq('id', userId)
          .maybeSingle();
      return (response?['is_admin'] as bool?) ?? false;
    } on Object catch (e, st) {
      AppLogger.w('AuthRemoteDataSource.fetchIsAdmin failed', e, st);
      return false;
    }
  }

  /// Current Supabase session, or null.
  Session? get currentSession => _client.auth.currentSession;

  /// Stream of auth state changes.
  Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange.map((event) => event.event);
}
