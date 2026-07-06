/// Contact providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/providers/sync_providers.dart';
import 'data/datasources/contact_local_data_source.dart';
import 'data/datasources/contact_remote_data_source.dart';
import 'data/repositories/contact_repository_impl.dart';
import 'domain/entities/contact_entity.dart';
import 'domain/repositories/contact_repository.dart';
import 'domain/usecases/contact_usecases.dart';

final contactRemoteDataSourceProvider = Provider<ContactRemoteDataSource>((ref) {
  return ContactRemoteDataSource(ref.watch(supabaseClientProvider));
});

final contactLocalDataSourceProvider = Provider<ContactLocalDataSource>((ref) {
  return ContactLocalDataSource();
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepositoryImpl(
    remote: ref.watch(contactRemoteDataSourceProvider),
    local: ref.watch(contactLocalDataSourceProvider),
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

final scanAndEnqueueContactsUsecaseProvider =
    Provider<ScanAndEnqueueContactsUsecase>((ref) {
  return ScanAndEnqueueContactsUsecase(ref.watch(contactRepositoryProvider));
});

final listContactsUsecaseProvider = Provider<ListContactsUsecase>((ref) {
  return ListContactsUsecase(ref.watch(contactRepositoryProvider));
});

final contactUploadWorkerProvider = Provider<ContactUploadWorker>((ref) {
  return ContactUploadWorker(ref.watch(contactRemoteDataSourceProvider));
});

final contactsListProvider =
    FutureProvider.family<List<ContactEntity>, int>((ref, page) async {
  final usecase = ref.watch(listContactsUsecaseProvider);
  final result = await usecase(limit: 200, offset: page * 200);
  return result.fold((f) => throw f, (c) => c);
});
