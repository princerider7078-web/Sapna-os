/// Sync engine state (UI-facing).
library;

import 'package:equatable/equatable.dart';

enum SyncEngineStatus {
  idle,
  running,
  paused,
  error,
}

class SyncEngineState extends Equatable {
  const SyncEngineState({
    required this.status,
    this.pendingCount = 0,
    this.failedCount = 0,
    this.processedThisRun = 0,
    this.lastError,
    this.lastRunAt,
  });

  final SyncEngineStatus status;
  final int pendingCount;
  final int failedCount;
  final int processedThisRun;
  final String? lastError;
  final DateTime? lastRunAt;

  factory SyncEngineState.initial() => const SyncEngineState(
        status: SyncEngineStatus.idle,
      );

  SyncEngineState copyWith({
    SyncEngineStatus? status,
    int? pendingCount,
    int? failedCount,
    int? processedThisRun,
    String? lastError,
    DateTime? lastRunAt,
  }) {
    return SyncEngineState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
      processedThisRun: processedThisRun ?? this.processedThisRun,
      lastError: lastError ?? this.lastError,
      lastRunAt: lastRunAt ?? this.lastRunAt,
    );
  }

  @override
  List<Object?> get props => [
        status, pendingCount, failedCount,
        processedThisRun, lastError, lastRunAt,
      ];
}
