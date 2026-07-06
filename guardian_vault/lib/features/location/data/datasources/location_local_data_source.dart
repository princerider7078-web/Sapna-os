/// Location local data source — uses `geolocator`.
library;

import 'package:crypto/crypto.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class LocationLocalDataSource {
  /// Get the current GPS position. Throws if permission denied or
  /// location services disabled.
  Future<Map<String, dynamic>> captureCurrent() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw UnknownException('Location services disabled');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw UnknownException('Location permission denied');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final capturedAt = DateTime.now();
      final hash = _hash(pos.latitude, pos.longitude, capturedAt);
      return {
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'accuracyM': pos.accuracy,
        'altitudeM': pos.altitude,
        'speedMps': pos.speed,
        'headingDeg': pos.heading,
        'capturedAt': capturedAt,
        'hash': hash,
      };
    } on Object catch (e, st) {
      AppLogger.w('LocationLocalDataSource.captureCurrent failed', e, st);
      throw UnknownException('Location capture failed', e);
    }
  }

  String _hash(double lat, double lng, DateTime t) {
    // Round to 6 decimal places (~10cm) for dedup — if the user stands still
    // and we capture twice in the same minute, only one upload happens.
    final s = '${lat.toStringAsFixed(6)}|${lng.toStringAsFixed(6)}|'
        '${t.toIso8601String().substring(0, 16)}';
    return sha256.convert(utf8.encode(s)).toString();
  }
}
