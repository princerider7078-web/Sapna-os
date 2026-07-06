/// Photo providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/providers/sync_providers.dart';
import 'data/datasources/photo_local_data_source.dart';
import 'data/datasources/photo_remote_data_source.dart';
import 'data/repositories/photo_repository_impl.dart';
import 'data/workers/photo_upload_worker.dart';
import 'domain/entities/photo_entity.dart';
import 'domain/repositories/photo_repository.dart';
import 'domain/usecases/photo_usecases.dart';

final photoRemoteDataSourceProvider = Provider<PhotoRemoteDataSource>((ref) {
  return PhotoRemoteDataSource(ref.watch(supabaseClientProvider));
});

final photoLocalDataSourceProvider = Provider<PhotoLocalDataSource>((ref) {
  return PhotoLocalDataSource();
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return PhotoRepositoryImpl(
    remote: ref.watch(photoRemoteDataSourceProvider),
    local: ref.watch(photoLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
    currentUserId: () {
      final s = ref.read(authStateProvider);
      return s.maybeWhen(authenticated: (u) => u.id, orElse: () => '');
    },
    currentDeviceId: () {
      final d = ref.read(deviceStateProvider).valueOrNull;
      return d?.id ?? '';
    },
    enqueue: ({required resourceType, required payload, required priority, hash}) {
      return enqueuePhoto(
        ref,
        resourceType: resourceType,
        payload: payload,
        priority: priority,
        hash: hash,
      );
    },
  );
});

final scanAndEnqueuePhotosUsecaseProvider =
    Provider<ScanAndEnqueuePhotosUsecase>((ref) {
  return ScanAndEnqueuePhotosUsecase(ref.watch(photoRepositoryProvider));
});

final listPhotosUsecaseProvider = Provider<ListPhotosUsecase>((ref) {
  return ListPhotosUsecase(ref.watch(photoRepositoryProvider));
});

final getPhotoUsecaseProvider = Provider<GetPhotoUsecase>((ref) {
  return GetPhotoUsecase(ref.watch(photoRepositoryProvider));
});

final deletePhotoUsecaseProvider = Provider<DeletePhotoUsecase>((ref) {
  return DeletePhotoUsecase(ref.watch(photoRepositoryProvider));
});

final photoSignedUrlUsecaseProvider = Provider<PhotoSignedUrlUsecase>((ref) {
  return PhotoSignedUrlUsecase(ref.watch(photoRepositoryProvider));
});

/// Stream of photos (paginated, refreshable).
final photosListProvider =
    FutureProvider.family<List<PhotoEntity>, int>((ref, page) async {
  final usecase = ref.watch(listPhotosUsecaseProvider);
  final result = await usecase(limit: 50, offset: page * 50);
  return result.fold(
    (f) => throw f,
    (photos) => photos,
  );
});

/// Override the Phase 4 stub PhotoUploadWorker with the real one.
final photoUploadWorkerProvider = Provider<PhotoUploadWorker>((ref) {
  return PhotoUploadWorker(ref.watch(photoRemoteDataSourceProvider));
});
