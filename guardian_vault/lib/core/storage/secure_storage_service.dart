/// Secure storage service.
///
/// Wraps `flutter_secure_storage` (Android Keystore-backed) for persisting
/// the JWT access token + refresh token. Never write secrets to shared prefs.
///
/// PRD §29 — Secure Local Storage.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  final FlutterSecureStorage _storage;

  // Keys are namespaced to avoid collisions if app is reinstalled.
  static const _kAccessToken = 'gv.auth.access_token';
  static const _kRefreshToken = 'gv.auth.refresh_token';
  static const _kUserId = 'gv.auth.user_id';
  static const _kEmail = 'gv.auth.email';
  static const _kExpiresAt = 'gv.auth.expires_at';

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String email,
    required DateTime expiresAt,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
      _storage.write(key: _kUserId, value: userId),
      _storage.write(key: _kEmail, value: email),
      _storage.write(key: _kExpiresAt, value: expiresAt.toIso8601String()),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);
  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);
  Future<String?> getUserId() => _storage.read(key: _kUserId);
  Future<String?> getEmail() => _storage.read(key: _kEmail);

  Future<DateTime?> getExpiresAt() async {
    final raw = await _storage.read(key: _kExpiresAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      _storage.delete(key: _kUserId),
      _storage.delete(key: _kEmail),
      _storage.delete(key: _kExpiresAt),
    ]);
  }
}
