/// Session manager.
///
/// Coordinates auth state between Supabase, secure storage, and Riverpod.
/// - On login: persists tokens to secure storage.
/// - On logout: clears secure storage + tells Supabase to sign out.
/// - On app start: restores session from secure storage if present and valid.
///
/// PRD §10 — Authentication System Requirements.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logger/app_logger.dart';
import '../storage/secure_storage_service.dart';

class SessionManager {
  SessionManager({
    required GoTrueClient auth,
    required SecureStorageService secureStorage,
  })  : _auth = auth,
        _secureStorage = secureStorage;

  final GoTrueClient _auth;
  final SecureStorageService _secureStorage;

  /// Restore the previous session from secure storage, if any.
  ///
  /// Called at app start. Returns the current [Session] if restoration
  /// succeeded, otherwise null.
  Future<Session?> restore() async {
    try {
      final accessToken = await _secureStorage.getAccessToken();
      final refreshToken = await _secureStorage.getRefreshToken();
      if (accessToken == null || refreshToken == null) {
        AppLogger.d('SessionManager: no stored session');
        return null;
      }

      final response = await _auth.recoverSession(
        Session(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresIn: 3600,
          tokenType: 'bearer',
          user: User(
            id: '',
            appMetadata: {},
            userMetadata: {},
            aud: '',
            createdAt: '',
          ),
        ),
      );
      if (response.session == null) {
        await _secureStorage.clearSession();
        AppLogger.w('SessionManager: stored session rejected, cleared');
        return null;
      }
      AppLogger.i('SessionManager: session restored');
      return response.session;
    } on Object catch (e, st) {
      AppLogger.w('SessionManager: restore failed', e, st);
      await _secureStorage.clearSession();
      return null;
    }
  }

  /// Persist current session to secure storage.
  Future<void> persist(Session session) async {
    await _secureStorage.saveSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      userId: session.user.id,
      email: session.user.email ?? '',
      expiresAt: DateTime.now().add(Duration(seconds: session.expiresIn)),
    );
  }

  /// Clear all local session data. Does NOT call Supabase signOut — that's
  /// the repository's responsibility.
  Future<void> clearLocal() async {
    await _secureStorage.clearSession();
    AppLogger.i('SessionManager: local session cleared');
  }
}
