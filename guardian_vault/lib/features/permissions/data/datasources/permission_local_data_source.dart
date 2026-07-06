/// Persists the user's "skipped" flag + last-checked timestamp per permission
/// to `shared_preferences`. Lightweight — no need for Isar here.
///
/// We don't persist the actual grant status (the OS is the source of truth
/// for that). We only persist meta-info: "user explicitly skipped this"
/// or "last time we asked was X".
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/permission_entity.dart';

class PermissionLocalDataSource {
  static const _kSkippedKey = 'gv.permissions.skipped';
  static const _kCheckedAtKey = 'gv.permissions.checked_at';

  Future<Set<String>> getSkipped() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kSkippedKey);
      if (raw == null) return <String>{};
      final list = (jsonDecode(raw) as List).cast<String>();
      return list.toSet();
    } on Object catch (e) {
      throw UnknownException('Could not read skipped permissions', e);
    }
  }

  Future<void> markSkipped(AppPermission p) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await getSkipped();
      current.add(p.name);
      await prefs.setString(_kSkippedKey, jsonEncode(current.toList()));
    } on Object catch (e) {
      throw UnknownException('Could not mark permission skipped', e);
    }
  }

  Future<void> clearSkipped(AppPermission p) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await getSkipped();
      current.remove(p.name);
      await prefs.setString(_kSkippedKey, jsonEncode(current.toList()));
    } on Object catch (e) {
      throw UnknownException('Could not clear skipped flag', e);
    }
  }

  Future<DateTime?> lastCheckedAt(AppPermission p) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('${_kCheckedAtKey}.${p.name}');
      if (raw == null) return null;
      return DateTime.tryParse(raw);
    } on Object catch (e) {
      throw UnknownException('Could not read last-checked timestamp', e);
    }
  }

  Future<void> setLastCheckedAt(AppPermission p, DateTime at) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_kCheckedAtKey}.${p.name}',
        at.toIso8601String(),
      );
    } on Object catch (e) {
      throw UnknownException('Could not persist last-checked timestamp', e);
    }
  }
}
