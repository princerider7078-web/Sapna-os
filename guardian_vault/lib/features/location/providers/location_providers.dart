/// Location providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../sync/providers/sync_providers.dart';
import 'data/datasources/location_local_data_source.dart';
import 'data/datasources/location_remote_data_source.dart';
import 'data/repositories/location_repository_impl.dart';
import 'domain/entities/location_entity.dart';
import 'domain/repositories/location_repository.dart';
import 'domain/usecases/location_usecases.dart';

final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>((ref) {
  return LocationRemoteDataSource(ref.watch(supabaseClientProvider));
});

final locationLocalDataSourceProvider = Provider<LocationLocalDataSource>((ref) {
  return LocationLocalDataSource();
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(
    remote: ref.watch(locationRemoteDataSourceProvider),
    local: ref.watch(locationLocalDataSourceProvider),
    currentUserId: () {
      final s = ref.read(authStateProvider);
      return s.maybeWhen(authenticated: (u) => u.id, orElse: () => '');
    },
    currentDeviceId: () {
      final d = ref.read(deviceStateProvider).valueOrNull;
      return d?.id ?? '';
    },
    enqueue: ({required resourceType, required payload, required priority, hash}) {
      return enqueuePhoto(ref,
          resourceType: resourceType,
          payload: payload,
          priority: priority,
          hash: hash);
    },
  );
});

final captureAndEnqueueLocationUsecaseProvider =
    Provider<CaptureAndEnqueueLocationUsecase>((ref) {
  return CaptureAndEnqueueLocationUsecase(ref.watch(locationRepositoryProvider));
});

final listLocationsUsecaseProvider = Provider<ListLocationsUsecase>((ref) {
  return ListLocationsUsecase(ref.watch(locationRepositoryProvider));
});

final locationUploadWorkerProvider = Provider<LocationUploadWorker>((ref) {
  return LocationUploadWorker(ref.watch(locationRemoteDataSourceProvider));
});

final locationsListProvider =
    FutureProvider.family<List<LocationEntity>, int>((ref, page) async {
  final usecase = ref.watch(listLocationsUsecaseProvider);
  final result = await usecase(limit: 200, offset: page * 200);
  return result.fold((f) => throw f, (c) => c);
});
