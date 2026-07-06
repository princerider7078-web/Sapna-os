/// Application root widget.
///
/// Wraps [MaterialApp.router] with the Guardian Vault theme + GoRouter.
/// Phase 3: wraps router in [AppLifecycleObserver] so device heartbeat
/// fires on app resume.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/providers/settings_providers.dart';
import 'app_lifecycle_observer.dart';
import 'router.dart';

class GuardianVaultApp extends ConsumerWidget {
  const GuardianVaultApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    return AppLifecycleObserver(
      child: MaterialApp.router(
        title: 'Guardian Vault',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}
