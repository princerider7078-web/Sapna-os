/// Permission types Guardian Vault cares about.
///
/// Mirrors PRD §11 — Permission System Requirements.
library;

/// Logical permission identifiers. Decoupled from platform-specific
/// `Permission` (permission_handler) so the domain layer stays pure Dart.
enum AppPermission {
  photos,
  videos,
  contacts,
  callLog,
  locationForeground,
  locationBackground,
  notifications,
  batteryOptimization,
  autoStart,
}

/// Where we are in the permission lifecycle for one permission.
enum PermissionStatusKind {
  /// Haven't asked yet.
  notDetermined,

  /// Granted.
  granted,

  /// Denied but can ask again.
  denied,

  /// Denied permanently — must deep-link to system Settings.
  permanentlyDenied,

  /// Restricted by OS / MDM / parental controls.
  restricted,

  /// Not applicable on this device / OS version.
  notApplicable,

  /// User explicitly skipped our rationale screen.
  skipped,
}

/// One permission's current status.
class PermissionEntity {
  const PermissionEntity({
    required this.permission,
    required this.status,
    this.lastCheckedAt,
    this.lastReason,
  });

  final AppPermission permission;
  final PermissionStatusKind status;
  final DateTime? lastCheckedAt;
  final String? lastReason;

  bool get isUsable =>
      status == PermissionStatusKind.granted ||
      status == PermissionStatusKind.notApplicable;

  PermissionEntity copyWith({
    PermissionStatusKind? status,
    DateTime? lastCheckedAt,
    String? lastReason,
  }) {
    return PermissionEntity(
      permission: permission,
      status: status ?? this.status,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastReason: lastReason ?? this.lastReason,
    );
  }
}
