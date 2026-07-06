/// User settings entity.
///
/// Backed by Supabase `settings` table (1:1 with profiles). Mirror of
/// the row, pure-Dart for the domain layer.
library;

import 'package:equatable/equatable.dart';

enum ThemeModeSetting { light, dark, system }

extension ThemeModeSettingX on ThemeModeSetting {
  String get string => name;
  static ThemeModeSetting fromString(String s) => switch (s) {
        'light' => ThemeModeSetting.light,
        'dark' => ThemeModeSetting.dark,
        _ => ThemeModeSetting.system,
      };
}

class SettingsEntity extends Equatable {
  const SettingsEntity({
    required this.userId,
    this.autoBackup = true,
    this.wifiOnly = true,
    this.mobileDataAllowed = false,
    this.themeMode = ThemeModeSetting.system,
    this.syncFrequencySec = 3600,
    this.notificationsEnabled = true,
  });

  final String userId;
  final bool autoBackup;
  final bool wifiOnly;
  final bool mobileDataAllowed;
  final ThemeModeSetting themeMode;
  final int syncFrequencySec;
  final bool notificationsEnabled;

  SettingsEntity copyWith({
    bool? autoBackup,
    bool? wifiOnly,
    bool? mobileDataAllowed,
    ThemeModeSetting? themeMode,
    int? syncFrequencySec,
    bool? notificationsEnabled,
  }) {
    return SettingsEntity(
      userId: userId,
      autoBackup: autoBackup ?? this.autoBackup,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      mobileDataAllowed: mobileDataAllowed ?? this.mobileDataAllowed,
      themeMode: themeMode ?? this.themeMode,
      syncFrequencySec: syncFrequencySec ?? this.syncFrequencySec,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  List<Object?> get props => [
        userId, autoBackup, wifiOnly, mobileDataAllowed,
        themeMode, syncFrequencySec, notificationsEnabled,
      ];
}
