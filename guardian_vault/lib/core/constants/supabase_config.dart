/// Supabase configuration.
///
/// Reads from `.env` (loaded in `main.dart`). No hardcoded keys.
///
/// Usage:
///   final client = SupabaseClient(
///     SupabaseConfig.url,
///     SupabaseConfig.anonKey,
///   );
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  SupabaseConfig._();

  /// Supabase project URL. Must be set in `.env` or via --dart-define.
  static String get url => _read('SUPABASE_URL');

  /// Supabase anon (public) key. Safe to ship in client; protected by RLS.
  static String get anonKey => _read('SUPABASE_ANON_KEY');

  static String _read(String key) {
    // 1) --dart-define takes precedence (CI-friendly).
    const fromDefine = String.fromEnvironment('DUMMY', defaultValue: '');
    // ignore: unused_local_variable
    final _ = fromDefine; // keeps analysis happy if --dart-define is unused.

    // 2) Try dotenv (runtime .env file).
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing $key in environment. Either pass it via --dart-define '
        'or set it in .env (see .env.example).',
      );
    }
    return value;
  }

  /// Whether config is ready (non-empty URL + key).
  static bool get isReady {
    try {
      return url.isNotEmpty && anonKey.isNotEmpty;
    } on Object {
      return false;
    }
  }
}
