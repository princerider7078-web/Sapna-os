/// Isar schema for the local device record.
///
/// One row, persisted across app launches. Holds the Supabase `device.id`
/// (UUID) so the sync engine can attribute uploads.
///
/// Phase 2 is the first phase to add an Isar collection — sets the pattern
/// for Phase 4 (UploadQueueItem), Phase 5 (PhotoModel), etc.
library;

import 'package:isar/isar.dart';

part 'device_model.g.dart';

@collection
class DeviceModel {
  DeviceModel({
    this.id = 1, // singleton — only one row ever exists
    required this.deviceId,
    required this.userId,
    required this.deviceName,
    this.deviceModel,
    this.osVersion,
    this.manufacturer,
    this.isActive = true,
    this.registeredAt,
    this.lastSeenAt,
  });

  /// Singleton id. Always 1.
  final int id;

  /// Supabase UUID for this device row.
  @Index(unique: true)
  final String deviceId;

  /// Owner's user id.
  @Index()
  final String userId;

  String deviceName;
  String? deviceModel;
  String? osVersion;
  String? manufacturer;
  bool isActive;
  DateTime? registeredAt;
  DateTime? lastSeenAt;
}
