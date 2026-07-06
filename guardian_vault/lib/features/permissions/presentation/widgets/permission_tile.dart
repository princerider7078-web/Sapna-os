/// One row in the permission onboarding list.
library;

import 'package:flutter/material.dart';

import '../../domain/entities/permission_entity.dart';

class PermissionTile extends StatelessWidget {
  const PermissionTile({
    super.key,
    required this.entity,
    required this.onRequest,
    required this.onOpenSettings,
    required this.onSkip,
  });

  final PermissionEntity entity;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final status = entity.status;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            _icon(status, cs),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_label(entity.permission),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    _description(entity.permission),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  _statusChip(status, cs),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _trailing(status),
          ],
        ),
      ),
    );
  }

  Widget _icon(PermissionStatusKind s, ColorScheme cs) {
    final icon = _iconFor(entity.permission);
    final color = s == PermissionStatusKind.granted
        ? cs.primary
        : cs.onSurfaceVariant;
    return CircleAvatar(
      backgroundColor: cs.surfaceContainerHighest,
      child: Icon(icon, color: color),
    );
  }

  Widget _statusChip(PermissionStatusKind s, ColorScheme cs) {
    final (label, color) = switch (s) {
      PermissionStatusKind.granted => ('Granted', cs.primary),
      PermissionStatusKind.denied => ('Denied', cs.error),
      PermissionStatusKind.permanentlyDenied =>
        ('Blocked — open Settings', cs.error),
      PermissionStatusKind.restricted => ('Restricted', cs.error),
      PermissionStatusKind.notApplicable => ('Not applicable', cs.outline),
      PermissionStatusKind.skipped => ('Skipped', cs.outline),
      PermissionStatusKind.notDetermined => ('Not asked yet', cs.outline),
    };
    return Chip(
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _trailing(PermissionStatusKind s) {
    switch (s) {
      case PermissionStatusKind.granted:
      case PermissionStatusKind.notApplicable:
        return const Icon(Icons.check_circle, color: Colors.green);
      case PermissionStatusKind.permanentlyDenied:
        return OutlinedButton(
          onPressed: onOpenSettings,
          child: const Text('Open Settings'),
        );
      case PermissionStatusKind.skipped:
        return TextButton(onPressed: onRequest, child: const Text('Ask'));
      default:
        return FilledButton(onPressed: onRequest, child: const Text('Allow'));
    }
  }

  static IconData _iconFor(AppPermission p) {
    switch (p) {
      case AppPermission.photos:
        return Icons.photo_outlined;
      case AppPermission.videos:
        return Icons.video_library_outlined;
      case AppPermission.contacts:
        return Icons.contact_page_outlined;
      case AppPermission.callLog:
        return Icons.phone_in_talk_outlined;
      case AppPermission.locationForeground:
        return Icons.my_location;
      case AppPermission.locationBackground:
        return Icons.location_on_outlined;
      case AppPermission.notifications:
        return Icons.notifications_outlined;
      case AppPermission.batteryOptimization:
        return Icons.battery_full;
      case AppPermission.autoStart:
        return Icons.play_circle_outline;
    }
  }

  static String _label(AppPermission p) {
    switch (p) {
      case AppPermission.photos:
        return 'Photos';
      case AppPermission.videos:
        return 'Videos';
      case AppPermission.contacts:
        return 'Contacts';
      case AppPermission.callLog:
        return 'Call history';
      case AppPermission.locationForeground:
        return 'Location (foreground)';
      case AppPermission.locationBackground:
        return 'Location (background)';
      case AppPermission.notifications:
        return 'Notifications';
      case AppPermission.batteryOptimization:
        return 'Battery optimization';
      case AppPermission.autoStart:
        return 'Auto-start (manufacturer)';
    }
  }

  static String _description(AppPermission p) {
    switch (p) {
      case AppPermission.photos:
        return 'Required to back up photos from your gallery.';
      case AppPermission.videos:
        return 'Required to back up videos from your gallery.';
      case AppPermission.contacts:
        return 'Backs up your contacts address book.';
      case AppPermission.callLog:
        return 'Backs up incoming / outgoing / missed call records.';
      case AppPermission.locationForeground:
        return 'Records your last known location while using the app.';
      case AppPermission.locationBackground:
        return 'Optional. Allows location updates when the app is closed.';
      case AppPermission.notifications:
        return 'Tells you about backup success / failure.';
      case AppPermission.batteryOptimization:
        return 'Disables battery saver killing our background sync.';
      case AppPermission.autoStart:
        return 'Some manufacturers (Xiaomi, Oppo, Vivo) require this for background sync.';
    }
  }
}
