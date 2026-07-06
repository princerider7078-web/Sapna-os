/// Device repository contract.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/device_entity.dart';

abstract class DeviceRepository {
  /// Register this device with the backend + persist locally.
  /// Returns the registered [DeviceEntity] (with backend-assigned id).
  Future<Either<Failure, DeviceEntity>> register();

  /// Read the locally-cached current device, if any.
  /// Does NOT hit the network.
  Future<Either<Failure, DeviceEntity?>> getCurrent();

  /// Update last_seen_at on the backend (heartbeat).
  Future<Either<Failure, Unit>> heartbeat();

  /// Mark this device as inactive on the backend + clear local cache.
  Future<Either<Failure, Unit>> unregister();
}
