/// Project-wide compile-time constants.
///
/// No secrets here — those live in `.env` and are read via [SupabaseConfig].
class AppConstants {
  AppConstants._();

  static const String envFileName = '.env';

  /// App display name.
  static const String appName = 'Guardian Vault';

  /// App version (mirrors pubspec).
  static const String appVersion = '0.1.0';

  /// Session timeout in seconds for inactive session warning.
  static const int sessionIdleTimeoutSeconds = 60 * 15;

  /// Network request timeout.
  static const int networkTimeoutSeconds = 30;

  /// Max retry attempts for failed uploads (used in Phase 4+).
  static const int maxRetryAttempts = 5;

  /// Pagination defaults (used by feature modules from Phase 5 onward).
  static const int defaultPageSize = 50;
}
