/// Call log providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/providers/sync_providers.dart';
import 'data/datasources/call_log_local_data_source.dart';
import 'data/datasources/call_log_remote_data_source.dart';
import 'data/repositories/call_log_repository_impl.dart';
import 'domain/entities/call_log_entity.dart';
import 'domain/repositories/call_log_repository.dart';
import 'domain/usecases/call_log_usecases.dart';

final callLogRemoteDataSourceProvider = Provider<CallLogRemoteDataSource>((ref) {
  return CallLogRemoteDataSource(ref.watch(supabaseClientProvider));
});

final callLogLocalDataSourceProvider = Provider<CallLogLocalDataSource>((ref) {
  return CallLogLocalDataSource();
});

final callLogRepositoryProvider = Provider<CallLogRepository>((ref) {
  return CallLogRepositoryImpl(
    remote: ref.watch(callLogRemoteDataSourceProvider),
    local: ref.watch(callLogLocalDataSourceProvider),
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

final scanAndEnqueueCallLogsUsecaseProvider =
    Provider<ScanAndEnqueueCallLogsUsecase>((ref) {
  return ScanAndEnqueueCallLogsUsecase(ref.watch(callLogRepositoryProvider));
});

final listCallLogsUsecaseProvider = Provider<ListCallLogsUsecase>((ref) {
  return ListCallLogsUsecase(ref.watch(callLogRepositoryProvider));
});

final callLogUploadWorkerProvider = Provider<CallLogUploadWorker>((ref) {
  return CallLogUploadWorker(ref.watch(callLogRemoteDataSourceProvider));
});

final callLogsListProvider =
    FutureProvider.family<List<CallLogEntity>, int>((ref, page) async {
  final usecase = ref.watch(listCallLogsUsecaseProvider);
  final result = await usecase(limit: 200, offset: page * 200);
  return result.fold((f) => throw f, (c) => c);
});
