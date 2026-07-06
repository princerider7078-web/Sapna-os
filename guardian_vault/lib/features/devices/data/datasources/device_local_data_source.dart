/// Local device cache backed by Isar.
///
/// Singleton row (id = 1) — only one device per app install.
library;

import 'package:isar/isar.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/storage/isar_schemas/device_model.dart';

class DeviceLocalDataSource {
  DeviceLocalDataSource(this._isar);
  final Isar _isar;

  /// Get the cached device, or null if not registered.
  Future<DeviceModel?> get() async {
    try {
      return _isar.deviceModels.get(1);
    } on Object catch (e, st) {
      AppLogger.w('DeviceLocalDataSource.get failed', e, st);
      throw DatabaseException('Could not read local device', e);
    }
  }

  /// Upsert the singleton device row.
  Future<void> upsert(DeviceModel model) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.deviceModels.put(model);
      });
    } on Object catch (e, st) {
      AppLogger.w('DeviceLocalDataSource.upsert failed', e, st);
      throw DatabaseException('Could not persist local device', e);
    }
  }

  /// Clear the singleton row.
  Future<void> clear() async {
    try {
      await _isar.writeTxn(() async {
        await _isar.deviceModels.delete(1);
      });
    } on Object catch (e, st) {
      AppLogger.w('DeviceLocalDataSource.clear failed', e, st);
      throw DatabaseException('Could not clear local device', e);
    }
  }

  /// Update last-seen timestamp without re-persisting the whole row.
  Future<void> touchLastSeen(DateTime at) async {
    try {
      await _isar.writeTxn(() async {
        final current = await _isar.deviceModels.get(1);
        if (current == null) return;
        current.lastSeenAt = at;
        await _isar.deviceModels.put(current);
      });
    } on Object catch (e, st) {
      AppLogger.w('DeviceLocalDataSource.touchLastSeen failed', e, st);
      throw DatabaseException('Could not update last-seen', e);
    }
  }
}
