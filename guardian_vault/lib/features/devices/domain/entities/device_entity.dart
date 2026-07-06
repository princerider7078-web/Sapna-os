/// Domain entity for a registered device.
library;

import 'package:equatable/equatable.dart';

class DeviceEntity extends Equatable {
  const DeviceEntity({
    required this.id,
    required this.userId,
    required this.deviceName,
    this.deviceModel,
    this.osVersion,
    this.manufacturer,
    this.isActive = true,
    this.registeredAt,
    this.lastSeenAt,
  });

  final String id;
  final String userId;
  final String deviceName;
  final String? deviceModel;
  final String? osVersion;
  final String? manufacturer;
  final bool isActive;
  final DateTime? registeredAt;
  final DateTime? lastSeenAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        deviceName,
        deviceModel,
        osVersion,
        manufacturer,
        isActive,
        registeredAt,
        lastSeenAt,
      ];

  DeviceEntity copyWith({
    String? id,
    String? userId,
    String? deviceName,
    String? deviceModel,
    String? osVersion,
    String? manufacturer,
    bool? isActive,
    DateTime? registeredAt,
    DateTime? lastSeenAt,
  }) {
    return DeviceEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      deviceName: deviceName ?? this.deviceName,
      deviceModel: deviceModel ?? this.deviceModel,
      osVersion: osVersion ?? this.osVersion,
      manufacturer: manufacturer ?? this.manufacturer,
      isActive: isActive ?? this.isActive,
      registeredAt: registeredAt ?? this.registeredAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }
}
