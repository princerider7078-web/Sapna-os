import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/call_log_entity.dart';
import '../../domain/repositories/call_log_repository.dart';

class ScanAndEnqueueCallLogsUsecase {
  ScanAndEnqueueCallLogsUsecase(this._repo);
  final CallLogRepository _repo;
  Future<Either<Failure, int>> call() => _repo.scanAndEnqueue();
}

class ListCallLogsUsecase {
  ListCallLogsUsecase(this._repo);
  final CallLogRepository _repo;
  Future<Either<Failure, List<CallLogEntity>>> call({
    int limit = 200,
    int offset = 0,
  }) =>
      _repo.list(limit: limit, offset: offset);
}

class CallLogUploadPayload {
  CallLogUploadPayload({
    required this.callType,
    required this.phoneNumber,
    required this.occurredAt,
    this.contactName,
    this.durationSec = 0,
    required this.hash,
  });
  final String callType;
  final String phoneNumber;
  final DateTime occurredAt;
  final String? contactName;
  final int durationSec;
  final String hash;

  Map<String, dynamic> toJson() => {
        'call_type': callType,
        'phone_number': phoneNumber,
        'occurred_at': occurredAt.toIso8601String(),
        'contact_name': contactName,
        'duration_sec': durationSec,
        'hash': hash,
      };
  String encode() => jsonEncode(toJson());
  static CallLogUploadPayload decode(String s) =>
      CallLogUploadPayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
  factory CallLogUploadPayload.fromJson(Map<String, dynamic> j) =>
      CallLogUploadPayload(
        callType: j['call_type'] as String,
        phoneNumber: j['phone_number'] as String,
        occurredAt: DateTime.parse(j['occurred_at'] as String),
        contactName: j['contact_name'] as String?,
        durationSec: (j['duration_sec'] as num?)?.toInt() ?? 0,
        hash: j['hash'] as String,
      );
}
