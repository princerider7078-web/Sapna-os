/// Sync log entity (audit trail).
library;

import 'package:equatable/equatable.dart';

class SyncLogEntity extends Equatable {
  const SyncLogEntity({
    required this.id,
    required this.userId,
    required this.activity,
    required this.status,
    required this.createdAt,
    this.deviceId,
    this.resourceType,
    this.details,
  });

  final String id;
  final String userId;
  final String? deviceId;
  final String activity;       // queue_run | upload | verify | heartbeat | etc.
  final String? resourceType;  // photo | video | contact | call_log | location
  final String status;         // success | failed | skipped
  final Map<String, dynamic>? details;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, activity, status, createdAt];
}
