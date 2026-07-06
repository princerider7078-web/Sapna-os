/// Talks to `permission_handler` (Android runtime permissions API) and
/// `app_settings` (deep-link to system Settings).
///
/// Wraps `Permission.request` / `Permission.status` and maps the result
/// to our domain entities. Throws [AppException] on unexpected errors.
library;

import 'package:app_settings/app_settings.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';
import '../../domain/entities/permission_entity.dart';
import '../models/permission_mapper.dart';

class PermissionSystemDataSource {
  PermissionSystemDataSource();

  /// Read current status without prompting.
  Future<PermissionStatusKind> statusOf(AppPermission p) async {
    if (p == AppPermission.autoStart) {
      return PermissionStatusKind.notApplicable;
    }
    try {
      final platform = PermissionMapper.toPlatform(p);
      if (platform == Permission.unknown) {
        return PermissionStatusKind.notApplicable;
      }
      final status = await platform.status;
      return PermissionMapper.toDomain(status);
    } on Object catch (e, st) {
      AppLogger.w('PermissionSystemDataSource.statusOf($p) failed', e, st);
      throw UnknownException('Permission status check failed', e);
    }
  }

  /// Request the permission. May show OS dialog.
  Future<PermissionStatusKind> request(AppPermission p) async {
    if (p == AppPermission.autoStart) {
      return PermissionStatusKind.notApplicable;
    }
    try {
      final platform = PermissionMapper.toPlatform(p);
      if (platform == Permission.unknown) {
        return PermissionStatusKind.notApplicable;
      }
      final status = await platform.request();
      return PermissionMapper.toDomain(status);
    } on Object catch (e, st) {
      AppLogger.w('PermissionSystemDataSource.request($p) failed', e, st);
      throw UnknownException('Permission request failed', e);
    }
  }

  /// Open system Settings → App details page. Used when permission is
  /// permanently denied (user must flip it on manually).
  Future<void> openAppSettings() async {
    try {
      await AppSettings.openAppSettings();
    } on Object catch (e, st) {
      AppLogger.w('PermissionSystemDataSource.openAppSettings failed', e, st);
      throw UnknownException('Could not open app settings', e);
    }
  }
}
