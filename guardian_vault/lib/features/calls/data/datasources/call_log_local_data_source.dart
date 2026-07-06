/// Call log local data source — uses `call_log` package.
library;

import 'package:call_log/call_log.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class CallLogLocalDataSource {
  Future<List<Map<String, dynamic>>> scan() async {
    try {
      final iterable = await CallLog.query();
      final out = <Map<String, dynamic>>[];
      for (final entry in iterable) {
        final callType = _mapType(entry.callType);
        final phoneNumber = entry.number ?? '';
        final occurredAt = DateTime.fromMillisecondsSinceEpoch(
          entry.timestamp ?? 0,
        );
        final durationSec = (entry.duration ?? 0).toInt();
        final hash = _hash(callType, phoneNumber, occurredAt, durationSec);
        out.add({
          'callType': callType,
          'phoneNumber': phoneNumber,
          'occurredAt': occurredAt,
          'contactName': entry.name,
          'durationSec': durationSec,
          'hash': hash,
        });
      }
      AppLogger.i('CallLogLocalDataSource.scan: ${out.length} entries');
      return out;
    } on Object catch (e, st) {
      AppLogger.w('CallLogLocalDataSource.scan failed', e, st);
      throw UnknownException('Call log scan failed', e);
    }
  }

  String _mapType(CallType? t) {
    if (t == null) return 'missed';
    return switch (t) {
      CallType.incoming => 'incoming',
      CallType.outgoing => 'outgoing',
      CallType.missed => 'missed',
      CallType.rejected => 'rejected',
      CallType.blocked => 'blocked',
      _ => 'missed',
    };
  }

  String _hash(String type, String num, DateTime t, int dur) {
    final s = '$type|$num|${t.toIso8601String()}|$dur';
    return sha256.convert(utf8.encode(s)).toString();
  }
}
