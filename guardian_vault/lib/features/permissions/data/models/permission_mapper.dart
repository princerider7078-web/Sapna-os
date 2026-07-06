/// Maps between `permission_handler`'s `Permission` and our [AppPermission].
///
/// Also handles Android version branching (Android 13+ uses
/// READ_MEDIA_IMAGES / READ_MEDIA_VIDEO; older uses storage).
library;

import 'package:permission_handler/permission_handler.dart';

import '../../domain/entities/permission_entity.dart';

class PermissionMapper {
  PermissionMapper._();

  /// Convert our [AppPermission] to the platform plugin's [Permission].
  static Permission toPlatform(AppPermission p) {
    switch (p) {
      case AppPermission.photos:
        return Permission.photos;
      case AppPermission.videos:
        // permission_handler exposes Permission.photos for image+video on
        // Android 13+ via READ_MEDIA_IMAGES. For videos specifically, we
        // request Permission.videos (Android 13+) and fall back to
        // Permission.storage on older OSes — handled by the plugin.
        return Permission.videos;
      case AppPermission.contacts:
        return Permission.contacts;
      case AppPermission.callLog:
        return Permission.phone;
      // Note: call log reads require READ_CALL_LOG. permission_handler
      // exposes Permission.phone (which covers CALL_LOG on Android).
      // We'll request both Permission.phone AND Permission.contacts to
      // ensure READ_CALL_LOG is in scope. Real implementation will
      // request Permission.phone, then verify call-log access via a
      // content resolver probe — done in the system data source.
      case AppPermission.locationForeground:
        return Permission.location;
      case AppPermission.locationBackground:
        return Permission.locationAlways;
      case AppPermission.notifications:
        return Permission.notification;
      case AppPermission.batteryOptimization:
        return Permission.ignoreBatteryOptimizations;
      case AppPermission.autoStart:
        // No system permission — manufacturer-specific. We treat as
        // "not applicable" at the OS layer; UI shows a guidance screen.
        return Permission.unknown;
    }
  }

  /// Convert platform `PermissionStatus` to our kind.
  static PermissionStatusKind toDomain(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return PermissionStatusKind.granted;
      case PermissionStatus.denied:
        return PermissionStatusKind.denied;
      case PermissionStatus.permanentlyDenied:
        return PermissionStatusKind.permanentlyDenied;
      case PermissionStatus.restricted:
        return PermissionStatusKind.restricted;
      case PermissionStatus.limited:
        // Partial access (e.g. Android 14 visual user-selected) — treat
        // as granted; UI can show a "partial" hint later.
        return PermissionStatusKind.granted;
      case PermissionStatus.provisional:
        return PermissionStatusKind.granted;
    }
  }
}
