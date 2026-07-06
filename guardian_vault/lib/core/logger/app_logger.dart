/// Logger wrapper.
///
/// In dev: pretty-print to console.
/// In prod: structured (could be wired to Sentry / Datadog later).
///
/// Every layer logs via [AppLogger]; never call `print()` directly.
library;

import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();

  static late final Logger _logger;
  static late final LoggerConfig _config;

  /// Initialise. Call once from `main()`.
  static void init(LoggerConfig config) {
    _config = config;
    _logger = Logger(
      level: config.level,
      printer: config.pretty
          ? PrettyPrinter(
              methodCount: 0,
              errorMethodCount: 8,
              lineLength: 100,
              colors: true,
              printEmojis: false,
              dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
            )
          : SimplePrinter(),
      output: _LogOutput(),
    );
  }

  static void d(String message) => _logger.d(message);
  static void i(String message) => _logger.i(message);
  static void w(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.w(message, error: error, stackTrace: stackTrace);
  static void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);

  /// Dev-friendly preset.
  static LoggerConfig devConfig() => const LoggerConfig(
        level: Level.debug,
        pretty: true,
      );

  /// Prod preset.
  static LoggerConfig prodConfig() => const LoggerConfig(
        level: Level.warning,
        pretty: false,
      );
}

class LoggerConfig {
  const LoggerConfig({required this.level, required this.pretty});
  final Level level;
  final bool pretty;
}

class _LogOutput extends ConsoleOutput {}
