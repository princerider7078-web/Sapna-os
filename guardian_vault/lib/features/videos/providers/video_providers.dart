/// Video providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/providers/sync_providers.dart';
import 'data/datasources/video_local_data_source.dart';
import 'data/datasources/video_remote_data_source.dart';
import 'data/repositories/video_repository_impl.dart';
import 'domain/entities/video_entity.dart';
import 'domain/repositories/video_repository.dart';
import 'domain/usecases/video_usecases.dart';

final videoRemoteDataSourceProvider = Provider<VideoRemoteDataSource>((ref) {
  return VideoRemoteDataSource(ref.watch(supabaseClientProvider));
});

final videoLocalDataSourceProvider = Provider<VideoLocalDataSource>((ref) {
  return VideoLocalDataSource();
});

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepositoryImpl(
    remote: ref.watch(videoRemoteDataSourceProvider),
    local: ref.watch(videoLocalDataSourceProvider),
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
      return enqueuePhoto(ref,
          resourceType: resourceType,
          payload: payload,
          priority: priority,
          hash: hash);
    },
  );
});

final scanAndEnqueueVideosUsecaseProvider =
    Provider<ScanAndEnqueueVideosUsecase>((ref) {
  return ScanAndEnqueueVideosUsecase(ref.watch(videoRepositoryProvider));
});

final listVideosUsecaseProvider = Provider<ListVideosUsecase>((ref) {
  return ListVideosUsecase(ref.watch(videoRepositoryProvider));
});

final deleteVideoUsecaseProvider = Provider<DeleteVideoUsecase>((ref) {
  return DeleteVideoUsecase(ref.watch(videoRepositoryProvider));
});

final videoUploadWorkerProvider = Provider<VideoUploadWorker>((ref) {
  return VideoUploadWorker(ref.watch(videoRemoteDataSourceProvider));
});

final videosListProvider =
    FutureProvider.family<List<VideoEntity>, int>((ref, page) async {
  final usecase = ref.watch(listVideosUsecaseProvider);
  final result = await usecase(limit: 50, offset: page * 50);
  return result.fold((f) => throw f, (v) => v);
});
