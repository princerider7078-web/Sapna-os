/// Sync log providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../../core/network/network_info.dart';
import 'data/repositories/sync_log_repository_impl.dart';
import 'domain/entities/sync_log_entity.dart';
import 'domain/repositories/sync_log_repository.dart';
import 'domain/usecases/sync_log_usecases.dart';

final syncLogRepositoryProvider = Provider<SyncLogRepository>((ref) {
  return SyncLogRepositoryImpl(
    client: ref.watch(supabaseClientProvider),
    networkInfo: ref.watch(networkInfoProvider),
    currentUserId: () {
      final s = ref.read(authStateProvider);
      return s.maybeWhen(authenticated: (u) => u.id, orElse: () => '');
    },
  );
});

final listSyncLogsUsecaseProvider = Provider<ListSyncLogsUsecase>((ref) {
  return ListSyncLogsUsecase(ref.watch(syncLogRepositoryProvider));
});

final insertSyncLogUsecaseProvider = Provider<InsertSyncLogUsecase>((ref) {
  return InsertSyncLogUsecase(ref.watch(syncLogRepositoryProvider));
});

final syncLogsListProvider =
    FutureProvider.family<List<SyncLogEntity>, int>((ref, page) async {
  final usecase = ref.watch(listSyncLogsUsecaseProvider);
  final result = await usecase(limit: 100, offset: page * 100);
  return result.fold((f) => throw f, (logs) => logs);
});
