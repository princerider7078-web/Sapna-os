/// Settings providers.
library;

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../auth/providers/auth_state.dart' as auth_state;
import '../../../../core/network/network_info.dart';
import 'data/datasources/settings_remote_data_source.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/entities/settings_entity.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/settings_usecases.dart';

final settingsRemoteDataSourceProvider = Provider<SettingsRemoteDataSource>(
  (ref) => SettingsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(
    remote: ref.watch(settingsRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
    currentUserId: () {
      final s = ref.read(authStateProvider);
      return s.maybeWhen(authenticated: (u) => u.id, orElse: () => '');
    },
  );
});

final getSettingsUsecaseProvider = Provider<GetSettingsUsecase>((ref) {
  return GetSettingsUsecase(ref.watch(settingsRepositoryProvider));
});

final updateSettingsUsecaseProvider = Provider<UpdateSettingsUsecase>((ref) {
  return UpdateSettingsUsecase(ref.watch(settingsRepositoryProvider));
});

/// Holds settings, with mutation helpers.
final settingsStateProvider =
    NotifierProvider<SettingsStateNotifier, AsyncValue<SettingsEntity>>(
        SettingsStateNotifier.new);

class SettingsStateNotifier
    extends Notifier<AsyncValue<SettingsEntity>> {
  @override
  AsyncValue<SettingsEntity> build() {
    Future.microtask(_load);
    return const AsyncValue.loading();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final usecase = ref.read(getSettingsUsecaseProvider);
      final result = await usecase();
      state = result.fold(
        (f) => AsyncValue.error(f, StackTrace.current),
        (s) => AsyncValue.data(s),
      );
    } on Object catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateField({
    bool? autoBackup,
    bool? wifiOnly,
    bool? mobileDataAllowed,
    ThemeModeSetting? themeMode,
    int? syncFrequencySec,
    bool? notificationsEnabled,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final next = current.copyWith(
      autoBackup: autoBackup,
      wifiOnly: wifiOnly,
      mobileDataAllowed: mobileDataAllowed,
      themeMode: themeMode,
      syncFrequencySec: syncFrequencySec,
      notificationsEnabled: notificationsEnabled,
    );
    state = AsyncValue.data(next); // optimistic
    final usecase = ref.read(updateSettingsUsecaseProvider);
    final result = await usecase(next);
    state = result.fold(
      (f) {
        // Revert on failure.
        state = AsyncValue.data(current).copyWithPrevious(AsyncValue.error(f, StackTrace.current));
        return AsyncValue.data(current);
      },
      (s) => AsyncValue.data(s),
    );
  }

  Future<void> refresh() => _load();
}

/// Bridge: settings.themeMode → Flutter ThemeMode.
final appThemeModeProvider = Provider<ThemeMode>((ref) {
  final s = ref.watch(settingsStateProvider).valueOrNull;
  return switch (s?.themeMode) {
    ThemeModeSetting.light => ThemeMode.light,
    ThemeModeSetting.dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});
