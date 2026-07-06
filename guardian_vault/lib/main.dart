/// Guardian Vault — application entry point.
///
/// Boots DI (Riverpod container), loads env, opens Isar, then hands
/// off to [GuardianVaultApp].
library;

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/constants/app_constants.dart';
import 'core/logger/app_logger.dart';

Future<void> main() async {
  // Always initialize bindings first.
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment file. In tests this is skipped.
  await dotenv.load(fileName: AppConstants.envFileName);

  // Boot logger.
  AppLogger.init(AppLogger.devConfig());

  AppLogger.i('Guardian Vault booting — env=${dotenv.env['APP_ENV'] ?? 'development'}');

  runApp(
    const ProviderScope(
      child: GuardianVaultApp(),
    ),
  );
}
