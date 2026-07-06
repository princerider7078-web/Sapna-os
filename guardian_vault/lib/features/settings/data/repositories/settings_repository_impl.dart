/// Settings repository impl.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_remote_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({
    required SettingsRemoteDataSource remote,
    required NetworkInfo networkInfo,
    required String Function() currentUserId,
  })  : _remote = remote,
        _networkInfo = networkInfo,
        _currentUserId = currentUserId;

  final SettingsRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final String Function() _currentUserId;

  @override
  Future<Either<Failure, SettingsEntity>> get() async {
    final userId = _currentUserId();
    if (userId.isEmpty) return left(const UnknownFailure('Not authenticated'));

    // Always try local cache first (offline-first).
    final cached = await _remote.loadCached(userId);
    if (!await _networkInfo.isConnected) {
      return right(cached);
    }
    try {
      final fresh = await _remote.fetch(userId);
      return right(fresh);
    } on AppException catch (e) {
      AppLogger.w('SettingsRepository.get failed, returning cache', e);
      return right(cached);
    } on Object catch (e, st) {
      AppLogger.e('SettingsRepository.get unknown', e, st);
      return right(cached);
    }
  }

  @override
  Future<Either<Failure, SettingsEntity>> update(SettingsEntity s) async {
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }
    try {
      final updated = await _remote.upsert(s);
      return right(updated);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('SettingsRepository.update failed', e, st);
      return left(UnknownFailure('Settings update failed', e, st));
    }
  }
}
