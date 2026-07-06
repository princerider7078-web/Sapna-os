/// Maps between Supabase JSON rows, Isar [DeviceModel], and domain
/// [DeviceEntity]. Keeps Isar + Supabase types out of the domain layer.
library;

import 'package:device_info_plus/device_info_plus.dart';

import '../../../../core/storage/isar_schemas/device_model.dart';
import '../../domain/entities/device_entity.dart';

class DeviceMapper {
  DeviceMapper._();

  /// Map a Supabase row (Map<String, dynamic>) to [DeviceEntity].
  static DeviceEntity fromSupabase(Map<String, dynamic> row) {
    return DeviceEntity(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      deviceName: row['device_name'] as String,
      deviceModel: row['device_model'] as String?,
      osVersion: row['os_version'] as String?,
      manufacturer: null,
      isActive: row['is_active'] as bool? ?? true,
      registeredAt: row['created_at'] != null
          ? DateTime.tryParse(row['created_at'] as String)
          : null,
      lastSeenAt: row['last_seen_at'] != null
          ? DateTime.tryParse(row['last_seen_at'] as String)
          : null,
    );
  }

  /// Map [AndroidDeviceInfo] + a chosen name to a row insert payload.
  static Map<String, dynamic> toSupabaseInsert({
    required String userId,
    required String deviceName,
    required AndroidDeviceInfo info,
  }) {
    return {
      'user_id': userId,
      'device_name': deviceName,
      'device_model': info.model,
      'os_version': info.version.release,
      'is_active': true,
      'last_seen_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Map Isar [DeviceModel] → [DeviceEntity].
  static DeviceEntity fromIsar(DeviceModel m) {
    return DeviceEntity(
      id: m.deviceId,
      userId: m.userId,
      deviceName: m.deviceName,
      deviceModel: m.deviceModel,
      osVersion: m.osVersion,
      manufacturer: m.manufacturer,
      isActive: m.isActive,
      registeredAt: m.registeredAt,
      lastSeenAt: m.lastSeenAt,
    );
  }

  /// Map [DeviceEntity] → Isar [DeviceModel] (singleton row, id=1).
  static DeviceModel toIsar(DeviceEntity e) {
    return DeviceModel(
      id: 1,
      deviceId: e.id,
      userId: e.userId,
      deviceName: e.deviceName,
      deviceModel: e.deviceModel,
      osVersion: e.osVersion,
      manufacturer: e.manufacturer,
      isActive: e.isActive,
      registeredAt: e.registeredAt,
      lastSeenAt: e.lastSeenAt,
    );
  }
}
