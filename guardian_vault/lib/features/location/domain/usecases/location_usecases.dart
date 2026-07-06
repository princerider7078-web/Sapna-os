import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class CaptureAndEnqueueLocationUsecase {
  CaptureAndEnqueueLocationUsecase(this._repo);
  final LocationRepository _repo;
  Future<Either<Failure, int>> call({String source = 'foreground'}) =>
      _repo.captureAndEnqueue(source: source);
}

class ListLocationsUsecase {
  ListLocationsUsecase(this._repo);
  final LocationRepository _repo;
  Future<Either<Failure, List<LocationEntity>>> call({
    int limit = 200,
    int offset = 0,
  }) =>
      _repo.list(limit: limit, offset: offset);
}

class LocationUploadPayload {
  LocationUploadPayload({
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    this.accuracyM,
    this.altitudeM,
    this.speedMps,
    this.headingDeg,
    required this.source,
    required this.hash,
  });

  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final double? accuracyM;
  final double? altitudeM;
  final double? speedMps;
  final double? headingDeg;
  final String source;
  final String hash;

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'captured_at': capturedAt.toIso8601String(),
        'accuracy_m': accuracyM,
        'altitude_m': altitudeM,
        'speed_mps': speedMps,
        'heading_deg': headingDeg,
        'source': source,
        'hash': hash,
      };
  String encode() => jsonEncode(toJson());
  static LocationUploadPayload decode(String s) =>
      LocationUploadPayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
  factory LocationUploadPayload.fromJson(Map<String, dynamic> j) =>
      LocationUploadPayload(
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        capturedAt: DateTime.parse(j['captured_at'] as String),
        accuracyM: (j['accuracy_m'] as num?)?.toDouble(),
        altitudeM: (j['altitude_m'] as num?)?.toDouble(),
        speedMps: (j['speed_mps'] as num?)?.toDouble(),
        headingDeg: (j['heading_deg'] as num?)?.toDouble(),
        source: j['source'] as String? ?? 'foreground',
        hash: j['hash'] as String,
      );
}
