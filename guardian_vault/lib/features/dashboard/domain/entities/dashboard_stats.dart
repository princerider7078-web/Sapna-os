/// Aggregated stats shown on the dashboard.
library;

import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  const DashboardStats({
    required this.photoCount,
    required this.videoCount,
    required this.contactCount,
    required this.callLogCount,
    required this.locationPointCount,
    required this.pendingUploadCount,
    required this.failedUploadCount,
    required this.lastSyncAt,
    required this.storageUsedBytes,
  });

  final int photoCount;
  final int videoCount;
  final int contactCount;
  final int callLogCount;
  final int locationPointCount;
  final int pendingUploadCount;
  final int failedUploadCount;
  final DateTime? lastSyncAt;
  final int storageUsedBytes;

  factory DashboardStats.empty() => const DashboardStats(
        photoCount: 0,
        videoCount: 0,
        contactCount: 0,
        callLogCount: 0,
        locationPointCount: 0,
        pendingUploadCount: 0,
        failedUploadCount: 0,
        lastSyncAt: null,
        storageUsedBytes: 0,
      );

  @override
  List<Object?> get props => [
        photoCount, videoCount, contactCount, callLogCount,
        locationPointCount, pendingUploadCount, failedUploadCount,
        lastSyncAt, storageUsedBytes,
      ];
}
