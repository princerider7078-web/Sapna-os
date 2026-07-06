/// Local notifications service.
///
/// Uses flutter_local_notifications to fire OS-level notifications for
/// backup events: started, completed, failed, permission required,
/// storage warning, battery warning, sync paused, retry scheduled.
///
/// PRD §28.
library;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../../core/logger/app_logger.dart';

class NotificationsService {
  NotificationsService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialised = false;

  Future<void> init() async {
    if (_initialised) return;
    try {
      const init = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(init);
      _initialised = true;
      AppLogger.i('NotificationsService initialised');
    } on Object catch (e, st) {
      AppLogger.w('NotificationsService.init failed', e, st);
    }
  }

  Future<void> show({
    required String title,
    required String body,
    NotificationCategory category = NotificationCategory.info,
  }) async {
    if (!_initialised) await init();
    try {
      const android = AndroidNotificationDetails(
        'guardian_vault_channel',
        'Guardian Vault',
        channelDescription: 'Backup status notifications',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const ios = DarwinNotificationDetails();
      await _plugin.show(
        _nextId(),
        title,
        body,
        const NotificationDetails(android: android, iOS: ios),
      );
    } on Object catch (e, st) {
      AppLogger.w('NotificationsService.show failed', e, st);
    }
  }

  int _nextId() => DateTime.now().millisecondsSinceEpoch.remainder(100000);
}

enum NotificationCategory {
  backupStarted,
  backupCompleted,
  backupFailed,
  permissionRequired,
  storageWarning,
  batteryWarning,
  syncPaused,
  retryScheduled,
  info,
}
