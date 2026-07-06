/// Isar schema for the upload queue.
///
/// Phase 4's core data structure. Every backup module (photos, videos,
/// contacts, calls, locations) enqueues items here; the sync engine
/// processes them in priority order.
///
/// Status flow:
///   pending → uploading → uploaded → verified
///   pending → uploading → failed → retry_scheduled → pending
///   pending → skipped_duplicate  (hash match)
///   pending → blocked_permission  (no permission)
library;

import 'package:isar/isar.dart';

part 'upload_queue_item.g.dart';

@collection
class UploadQueueItem {
  UploadQueueItem({
    Id id = Isar.autoIncrement,
    required this.userId,
    required this.deviceId,
    required this.resourceType, // 'photo' | 'video' | 'contact' | 'call_log' | 'location'
    required this.payload,      // JSON-encoded metadata
    required this.priority,
    required this.status,
    required this.createdAt,
    this.attemptCount = 0,
    this.maxAttempts = 5,
    this.lastErrorMessage,
    this.lastAttemptAt,
    this.nextRetryAt,
    this.hash,                  // for duplicate detection
    this.storagePath,           // Supabase storage path (set after upload)
    this.remoteId,              // Supabase row id (set after metadata insert)
  });

  @Id()
  Id id = Isar.autoIncrement;

  @Index()
  late String userId;

  @Index()
  late String deviceId;

  @Index()
  late String resourceType;

  /// Higher number = higher priority.
  late int priority;

  @Index()
  late String status;

  late DateTime createdAt;
  int attemptCount;
  int maxAttempts;
  String? lastErrorMessage;
  DateTime? lastAttemptAt;
  DateTime? nextRetryAt;

  String? hash;
  String? storagePath;
  String? remoteId;

  /// JSON-encoded payload (varies by resource type).
  late String payload;
}

/// Queue item statuses (mirrors PRD §18).
enum UploadStatus {
  pending,
  uploading,
  uploaded,
  verified,
  failed,
  retryScheduled,
  skippedDuplicate,
  blockedPermission;

  String get name => switch (this) {
        UploadStatus.pending => 'pending',
        UploadStatus.uploading => 'uploading',
        UploadStatus.uploaded => 'uploaded',
        UploadStatus.verified => 'verified',
        UploadStatus.failed => 'failed',
        UploadStatus.retryScheduled => 'retry_scheduled',
        UploadStatus.skippedDuplicate => 'skipped_duplicate',
        UploadStatus.blockedPermission => 'blocked_permission',
      };
}
