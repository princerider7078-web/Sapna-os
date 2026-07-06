/// Call log entity.
library;

import 'package:equatable/equatable.dart';

enum CallType { incoming, outgoing, missed, rejected, blocked }

extension CallTypeX on CallType {
  String get string => name;
  static CallType fromString(String s) => switch (s) {
        'incoming' => CallType.incoming,
        'outgoing' => CallType.outgoing,
        'missed' => CallType.missed,
        'rejected' => CallType.rejected,
        'blocked' => CallType.blocked,
        _ => CallType.missed,
      };
}

class CallLogEntity extends Equatable {
  const CallLogEntity({
    required this.id,
    required this.userId,
    required this.callType,
    required this.phoneNumber,
    required this.occurredAt,
    this.contactName,
    this.durationSec = 0,
    this.hash = '',
    this.syncedAt,
  });

  final String id;
  final String userId;
  final CallType callType;
  final String phoneNumber;
  final DateTime occurredAt;
  final String? contactName;
  final int durationSec;
  final String hash;
  final DateTime? syncedAt;

  @override
  List<Object?> get props => [id, hash];
}
