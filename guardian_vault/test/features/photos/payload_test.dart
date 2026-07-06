import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/features/photos/domain/usecases/photo_usecases.dart';
import 'package:guardian_vault/features/videos/domain/usecases/video_usecases.dart';
import 'package:guardian_vault/features/contacts/domain/usecases/contact_usecases.dart';
import 'package:guardian_vault/features/location/domain/usecases/location_usecases.dart';
import 'package:guardian_vault/features/calls/domain/usecases/call_log_usecases.dart';
import 'dart:convert';

void main() {
  group('Payload encode/decode round-trips', () {
    test('PhotoUploadPayload', () {
      final original = PhotoUploadPayload(
        localPath: '/tmp/p.jpg',
        fileName: 'p.jpg',
        sizeBytes: 1024,
        mimeType: 'image/jpeg',
        capturedAt: DateTime.utc(2026, 7, 6, 12, 0),
        hash: 'abc',
      );
      final decoded = PhotoUploadPayload.decode(original.encode());
      expect(decoded.localPath, original.localPath);
      expect(decoded.fileName, 'p.jpg');
      expect(decoded.sizeBytes, 1024);
      expect(decoded.mimeType, 'image/jpeg');
      expect(decoded.hash, 'abc');
      expect(decoded.capturedAt.toUtc(), original.capturedAt);
    });

    test('VideoUploadPayload', () {
      final original = VideoUploadPayload(
        localPath: '/tmp/v.mp4',
        fileName: 'v.mp4',
        sizeBytes: 5000000,
        mimeType: 'video/mp4',
        durationSec: 42,
        capturedAt: DateTime.utc(2026, 7, 6),
        hash: 'xyz',
      );
      final decoded = VideoUploadPayload.decode(original.encode());
      expect(decoded.durationSec, 42);
      expect(decoded.sizeBytes, 5000000);
    });

    test('ContactUploadPayload', () {
      final original = ContactUploadPayload(
        displayName: 'Alice',
        phoneNumbers: ['+1', '+2'],
        emails: ['a@b.co'],
        hash: 'h1',
        version: 3,
      );
      final decoded = ContactUploadPayload.decode(original.encode());
      expect(decoded.displayName, 'Alice');
      expect(decoded.phoneNumbers, ['+1', '+2']);
      expect(decoded.emails, ['a@b.co']);
      expect(decoded.version, 3);
    });

    test('CallLogUploadPayload', () {
      final original = CallLogUploadPayload(
        callType: 'incoming',
        phoneNumber: '+999',
        occurredAt: DateTime.utc(2026, 7, 6, 10, 30),
        contactName: 'Bob',
        durationSec: 60,
        hash: 'h2',
      );
      final decoded = CallLogUploadPayload.decode(original.encode());
      expect(decoded.callType, 'incoming');
      expect(decoded.phoneNumber, '+999');
      expect(decoded.durationSec, 60);
    });

    test('LocationUploadPayload', () {
      final original = LocationUploadPayload(
        latitude: 37.7749,
        longitude: -122.4194,
        capturedAt: DateTime.utc(2026, 7, 6),
        accuracyM: 5.0,
        source: 'foreground',
        hash: 'h3',
      );
      final decoded = LocationUploadPayload.decode(original.encode());
      expect(decoded.latitude, closeTo(37.7749, 0.0001));
      expect(decoded.longitude, closeTo(-122.4194, 0.0001));
      expect(decoded.accuracyM, 5.0);
    });

    test('Payloads produce valid JSON', () {
      final p = PhotoUploadPayload(
        localPath: '/x',
        fileName: 'x',
        sizeBytes: 0,
        mimeType: 'image/jpeg',
        capturedAt: DateTime.utc(2026),
        hash: 'h',
      );
      final decoded = jsonDecode(p.encode());
      expect(decoded, isA<Map<String, dynamic>>());
      expect(decoded['hash'], 'h');
    });
  });
}
