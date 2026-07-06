/// Device repository implementation.
///
/// Coordinates:
///   - Android device info (model, OS, manufacturer)
///   - Supabase `devices` table
///   - Isar local cache (singleton row, id=1)
///
/// PRD §10 — Each account linked to one or more devices.
library;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/device_entity.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_local_data_source.dart';
import '../datasources/device_remote_data_source.dart';
import '../models/device_mapper.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl({
    required DeviceRemoteDataSource remote,
    required DeviceLocalDataSource local,
    required NetworkInfo networkInfo,
    required DeviceInfoPlugin deviceInfo,
    required String Function() currentUserId,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo,
        _deviceInfo = deviceInfo,
        _currentUserId = currentUserId;

  final DeviceRemoteDataSource _remote;
  final DeviceLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final DeviceInfoPlugin _deviceInfo;
  final String Function() _currentUserId;

  @override
  Future<Either<Failure, DeviceEntity>> register() async {
    final userId = _currentUserId();
    if (userId.isEmpty) {
      return left(const UnknownFailure('Not authenticated'));
    }
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }

    try {
      final info = await _deviceInfo.androidInfo;
      final deviceName = _defaultName(info);

      // 1) Insert into Supabase.
      final row = await _remote.insert(
        userId: userId,
        deviceName: deviceName,
        info: info,
      );
      final entity = DeviceMapper.fromSupabase(row).copyWith(
        manufacturer: info.manufacturer,
        registeredAt: DateTime.now(),
        lastSeenAt: DateTime.now(),
      );

      // 2) Cache locally.
      await _local.upsert(DeviceMapper.toIsar(entity));

      AppLogger.i('DeviceRepository.register: device=${entity.id}');
      return right(entity);
    } on DatabaseException catch (e, st) {
      return left(ServerFailure(e.message, e, st));
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('DeviceRepository.register unknown error', e, st);
      return left(UnknownFailure('Device registration failed', e, st));
    }
  }

  @override
  Future<Either<Failure, DeviceEntity?>> getCurrent() async {
    try {
      final cached = await _local.get();
      if (cached == null) return right(null);
      return right(DeviceMapper.fromIsar(cached));
    } on DatabaseException catch (e, st) {
      return left(ServerFailure(e.message, e, st));
    } on Object catch (e, st) {
      AppLogger.e('DeviceRepository.getCurrent unknown error', e, st);
      return left(UnknownFailure('Could not read local device', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> heartbeat() async {
    try {
      final cached = await _local.get();
      if (cached == null) {
        return left(const UnknownFailure('No local device to heartbeat'));
      }
      if (!await _networkInfo.isConnected) {
        // Best-effort — just update local timestamp.
        await _local.touchLastSeen(DateTime.now());
        return right(unit);
      }
      await _remote.heartbeat(cached.deviceId);
      await _local.touchLastSeen(DateTime.now());
      return right(unit);
    } on DatabaseException catch (e, st) {
      return left(ServerFailure(e.message, e, st));
    } on Object catch (e, st) {
      AppLogger.e('DeviceRepository.heartbeat unknown error', e, st);
      return left(UnknownFailure('Heartbeat failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> unregister() async {
    try {
      final cached = await _local.get();
      if (cached != null) {
        if (await _networkInfo.isConnected) {
          await _remote.deactivate(cached.deviceId);
        }
        await _local.clear();
      }
      return right(unit);
    } on DatabaseException catch (e, st) {
      return left(ServerFailure(e.message, e, st));
    } on Object catch (e, st) {
      AppLogger.e('DeviceRepository.unregister unknown error', e, st);
      return left(UnknownFailure('Could not unregister device', e, st));
    }
  }

  String _defaultName(AndroidDeviceInfo info) {
    final manufacturer = info.manufacturer ?? '';
    final model = info.model ?? '';
    if (manufacturer.isEmpty) return model;
    return '$manufacturer $model';
  }
}
