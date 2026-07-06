/// Dashboard providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'domain/entities/dashboard_stats.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/fetch_dashboard_stats_usecase.dart';

final dashboardRepositoryProvider = FutureProvider<DashboardRepository>(
  (ref) async {
    final client = ref.watch(supabaseClientProvider);
    final isar = await ref.watch(isarProvider.future);
    return DashboardRepositoryImpl(
      client: client,
      isar: isar,
      networkInfo: ref.watch(networkInfoProvider),
      currentUserId: () {
        final state = ref.read(authStateProvider);
        return state.maybeWhen(
          authenticated: (user) => user.id,
          orElse: () => '',
        );
      },
    );
  },
);

final fetchDashboardStatsUsecaseProvider =
    FutureProvider<FetchDashboardStatsUsecase>((ref) async {
  return FetchDashboardStatsUsecase(await ref.watch(dashboardRepositoryProvider.future));
});

final dashboardStatsProvider =
    FutureProvider<DashboardStats>((ref) async {
  final usecase = await ref.watch(fetchDashboardStatsUsecaseProvider.future);
  final result = await usecase();
  return result.fold(
    (failure) => throw failure,
    (stats) => stats,
  );
});
