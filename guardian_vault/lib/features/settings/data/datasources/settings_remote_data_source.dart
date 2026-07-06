/// Settings remote data source — Supabase `settings` table (1:1 with profiles).
///
/// Caches a copy in shared_preferences for offline reads.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';
import '../../domain/entities/settings_entity.dart';

class SettingsRemoteDataSource {
  SettingsRemoteDataSource(this._client);
  final SupabaseClient _client;

  static const _kLocalCacheKey = 'gv.settings.local_cache';

  Future<SettingsEntity> fetch(String userId) async {
    try {
      final row = await _client
          .from('settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) {
        // Create default row on first access.
        final inserted = await _client.from('settings').insert({
          'user_id': userId,
        }).select().single();
        final entity = _rowToEntity(inserted);
        await _cacheLocal(entity);
        return entity;
      }
      final entity = _rowToEntity(row);
      await _cacheLocal(entity);
      return entity;
    } on PostgrestException catch (e) {
      AppLogger.w('SettingsRemoteDataSource.fetch Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('SettingsRemoteDataSource.fetch unknown', e, st);
      throw UnknownException('Settings fetch failed', e);
    }
  }

  Future<SettingsEntity> upsert(SettingsEntity settings) async {
    try {
      final row = await _client.from('settings').upsert(
        {
          'user_id': settings.userId,
          'auto_backup': settings.autoBackup,
          'wifi_only': settings.wifiOnly,
          'mobile_data_allowed': settings.mobileDataAllowed,
          'theme_mode': settings.themeMode.string,
          'sync_frequency_sec': settings.syncFrequencySec,
          'notifications_enabled': settings.notificationsEnabled,
        },
        onConflict: 'user_id',
      ).select().single();
      final entity = _rowToEntity(row);
      await _cacheLocal(entity);
      return entity;
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  /// Load cached settings (offline fallback). Returns default if no cache.
  Future<SettingsEntity> loadCached(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kLocalCacheKey);
      if (raw == null) return SettingsEntity(userId: userId);
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return SettingsEntity(
        userId: userId,
        autoBackup: j['auto_backup'] as bool? ?? true,
        wifiOnly: j['wifi_only'] as bool? ?? true,
        mobileDataAllowed: j['mobile_data_allowed'] as bool? ?? false,
        themeMode: ThemeModeSettingX.fromString(
            (j['theme_mode'] as String?) ?? 'system'),
        syncFrequencySec: (j['sync_frequency_sec'] as num?)?.toInt() ?? 3600,
        notificationsEnabled: j['notifications_enabled'] as bool? ?? true,
      );
    } on Object catch (_) {
      return SettingsEntity(userId: userId);
    }
  }

  Future<void> _cacheLocal(SettingsEntity s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLocalCacheKey,
      jsonEncode({
        'auto_backup': s.autoBackup,
        'wifi_only': s.wifiOnly,
        'mobile_data_allowed': s.mobileDataAllowed,
        'theme_mode': s.themeMode.string,
        'sync_frequency_sec': s.syncFrequencySec,
        'notifications_enabled': s.notificationsEnabled,
      }),
    );
  }

  SettingsEntity _rowToEntity(Map<String, dynamic> r) => SettingsEntity(
        userId: r['user_id'] as String,
        autoBackup: (r['auto_backup'] as bool?) ?? true,
        wifiOnly: (r['wifi_only'] as bool?) ?? true,
        mobileDataAllowed: (r['mobile_data_allowed'] as bool?) ?? false,
        themeMode: ThemeModeSettingX.fromString(
            (r['theme_mode'] as String?) ?? 'system'),
        syncFrequencySec: (r['sync_frequency_sec'] as num?)?.toInt() ?? 3600,
        notificationsEnabled: (r['notifications_enabled'] as bool?) ?? true,
      );
}
