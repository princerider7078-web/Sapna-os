/// Riverpod providers for the permissions feature.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/permission_local_data_source.dart';
import 'data/datasources/permission_system_data_source.dart';
import 'data/repositories/permission_repository_impl.dart';
import 'domain/entities/permission_entity.dart';
import 'domain/repositories/permission_repository.dart';
import 'domain/usecases/check_all_permissions_usecase.dart';
import 'domain/usecases/check_permission_usecase.dart';
import 'domain/usecases/open_app_settings_usecase.dart';
import 'domain/usecases/request_permission_usecase.dart';

// --- datasources ---
final permissionSystemDataSourceProvider =
    Provider<PermissionSystemDataSource>((ref) {
  return PermissionSystemDataSource();
});

final permissionLocalDataSourceProvider =
    Provider<PermissionLocalDataSource>((ref) {
  return PermissionLocalDataSource();
});

// --- repository ---
final permissionRepositoryProvider = Provider<PermissionRepository>((ref) {
  return PermissionRepositoryImpl(
    system: ref.watch(permissionSystemDataSourceProvider),
    local: ref.watch(permissionLocalDataSourceProvider),
  );
});

// --- usecases ---
final checkPermissionUsecaseProvider = Provider<CheckPermissionUsecase>((ref) {
  return CheckPermissionUsecase(ref.watch(permissionRepositoryProvider));
});

final requestPermissionUsecaseProvider =
    Provider<RequestPermissionUsecase>((ref) {
  return RequestPermissionUsecase(ref.watch(permissionRepositoryProvider));
});

final checkAllPermissionsUsecaseProvider =
    Provider<CheckAllPermissionsUsecase>((ref) {
  return CheckAllPermissionsUsecase(ref.watch(permissionRepositoryProvider));
});

final openAppSettingsUsecaseProvider =
    Provider<OpenAppSettingsUsecase>((ref) {
  return OpenAppSettingsUsecase(ref.watch(permissionRepositoryProvider));
});

// --- state ---

/// Holds the current status of every [AppPermission]. UI subscribes to this.
final permissionStateProvider =
    NotifierProvider<PermissionStateNotifier, Map<AppPermission, PermissionEntity>>(
        PermissionStateNotifier.new);

class PermissionStateNotifier
    extends Notifier<Map<AppPermission, PermissionEntity>> {
  @override
  Map<AppPermission, PermissionEntity> build() {
    // Kick off an async refresh on first build; UI shows "notDetermined"
    // until results land.
    Future.microtask(refreshAll);
    return {
      for (final p in AppPermission.values)
        p: PermissionEntity(
          permission: p,
          status: PermissionStatusKind.notDetermined,
        ),
    };
  }

  Future<void> refreshAll() async {
    final usecase = ref.read(checkAllPermissionsUsecaseProvider);
    final result = await usecase();
    result.fold(
      (_) => null,
      (entities) {
        state = {
          for (final e in entities) e.permission: e,
        };
      },
    );
  }

  Future<void> request(AppPermission p) async {
    final usecase = ref.read(requestPermissionUsecaseProvider);
    final result = await usecase(p);
    result.fold(
      (_) => null,
      (entity) {
        state = {...state, p: entity};
      },
    );
  }

  Future<void> markSkipped(AppPermission p) async {
    final repo = ref.read(permissionRepositoryProvider);
    await repo.markSkipped(p);
    final current = state[p];
    if (current != null) {
      state = {
        ...state,
        p: current.copyWith(
          status: PermissionStatusKind.skipped,
          lastCheckedAt: DateTime.now(),
          lastReason: 'user_skipped',
        ),
      };
    }
  }

  Future<void> openAppSettings() async {
    final usecase = ref.read(openAppSettingsUsecaseProvider);
    await usecase();
    // After returning from Settings, refresh all statuses.
    await refreshAll();
  }
}
