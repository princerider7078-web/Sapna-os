/// Location entity.
library;

import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  const LocationEntity({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    this.accuracyM,
    this.altitudeM,
    this.speedMps,
    this.headingDeg,
    this.source = 'foreground',
    this.hash = '',
    this.syncedAt,
  });

  final String id;
  final String userId;
  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final double? accuracyM;
  final double? altitudeM;
  final double? speedMps;
  final double? headingDeg;
  final String source;
  final String hash;
  final DateTime? syncedAt;

  @override
  List<Object?> get props => [id, hash];
}
