/// Notifications providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/providers/settings_providers.dart';
import 'data/services/notifications_service.dart';

final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  final s = NotificationsService();
  // Init eagerly.
  s.init();
  return s;
});

/// Fire a notification, gated by the user's settings.notificationsEnabled.
final notifyProvider =
    FutureProvider.family<void, ({String title, String body, NotificationCategory category})>(
  (ref, args) async {
    final settings = ref.watch(settingsStateProvider).valueOrNull;
    if (settings == null || !settings.notificationsEnabled) return;
    final svc = ref.watch(notificationsServiceProvider);
    await svc.show(
      title: args.title,
      body: args.body,
      category: args.category,
    );
  },
);
