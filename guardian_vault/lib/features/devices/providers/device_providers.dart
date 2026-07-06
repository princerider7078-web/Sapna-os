/// Riverpod providers for the devices feature.
library;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_info.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import 'data/datasources/device_local_data_source.dart';
import 'data/datasources/device_remote_data_source.dart';
import 'data/repositories/device_repository_impl.dart';
import 'domain/entities/device_entity.dart';
import 'domain/repositories/device_repository.dart';
import 'domain/usecases/get_current_device_usecase.dart';
import 'domain/usecases/register_device_usecase.dart';
import 'domain/usecases/update_device_last_seen_usecase.dart';

final deviceInfoPluginProvider = Provider<DeviceInfoPlugin>((ref) {
  return DeviceInfoPlugin();
});

final deviceRemoteDataSourceProvider = Provider<DeviceRemoteDataSource>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return DeviceRemoteDataSource(client);
});

/// Isar-backed local data source. Depends on [isarProvider] (FutureProvider).
final deviceLocalDataSourceProvider =
    FutureProvider<DeviceLocalDataSource>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return DeviceLocalDataSource(isar);
});

final deviceRepositoryProvider =
    FutureProvider<DeviceRepository>((ref) async {
  return DeviceRepositoryImpl(
    remote: ref.watch(deviceRemoteDataSourceProvider),
    local: await ref.watch(deviceLocalDataSourceProvider.future),
    networkInfo: ref.watch(networkInfoProvider),
    deviceInfo: ref.watch(deviceInfoPluginProvider),
    currentUserId: () {
      final state = ref.read(authStateProvider);
      return state.maybeWhen(
        authenticated: (user) => user.id,
        orElse: () => '',
      );
    },
  );
});

// --- usecases (FutureProvider because repo is async) ---

final registerDeviceUsecaseProvider =
    FutureProvider<RegisterDeviceUsecase>((ref) async {
  return RegisterDeviceUsecase(await ref.watch(deviceRepositoryProvider.future));
});

final getCurrentDeviceUsecaseProvider =
    FutureProvider<GetCurrentDeviceUsecase>((ref) async {
  return GetCurrentDeviceUsecase(
      await ref.watch(deviceRepositoryProvider.future));
});

final updateDeviceLastSeenUsecaseProvider =
    FutureProvider<UpdateDeviceLastSeenUsecase>((ref) async {
  return UpdateDeviceLastSeenUsecase(
      await ref.watch(deviceRepositoryProvider.future));
});

// --- state ---

/// Holds the current device, or null if not yet registered.
final deviceStateProvider =
    NotifierProvider<DeviceStateNotifier, AsyncValue<DeviceEntity?>>(
        DeviceStateNotifier.new);

class DeviceStateNotifier
    extends Notifier<AsyncValue<DeviceEntity?>> {
  @override
  AsyncValue<DeviceEntity?> build() {
    Future.microtask(_load);
    return const AsyncValue.loading();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final usecase = await ref.read(getCurrentDeviceUsecaseProvider.future);
      final result = await usecase();
      state = result.fold(
        (failure) => AsyncValue.error(failure, StackTrace.current),
        (device) => AsyncValue.data(device),
      );
    } on Object catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register() async {
    state = const AsyncValue.loading();
    try {
      final usecase = await ref.read(registerDeviceUsecaseProvider.future);
      final result = await usecase();
      state = result.fold(
        (failure) => AsyncValue.error(failure, StackTrace.current),
        (device) => AsyncValue.data(device),
      );
    } on Object catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> heartbeat() async {
    try {
      final usecase =
          await ref.read(updateDeviceLastSeenUsecaseProvider.future);
      await usecase();
    } on Object catch (_) {
      // best-effort — swallow
    }
  }

  Future<void> refresh() => _load();
}
