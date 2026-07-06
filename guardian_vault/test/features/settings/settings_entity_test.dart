import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/features/settings/domain/entities/settings_entity.dart';

void main() {
  group('SettingsEntity', () {
    test('default constructor sets sensible defaults', () {
      const s = SettingsEntity(userId: 'u1');
      expect(s.autoBackup, true);
      expect(s.wifiOnly, true);
      expect(s.mobileDataAllowed, false);
      expect(s.themeMode, ThemeModeSetting.system);
      expect(s.syncFrequencySec, 3600);
      expect(s.notificationsEnabled, true);
    });

    test('copyWith preserves userId', () {
      const s = SettingsEntity(userId: 'u1');
      final updated = s.copyWith(autoBackup: false, themeMode: ThemeModeSetting.dark);
      expect(updated.userId, 'u1');
      expect(updated.autoBackup, false);
      expect(updated.themeMode, ThemeModeSetting.dark);
      // Unchanged fields preserved.
      expect(updated.wifiOnly, true);
    });

    test('equality considers all fields', () {
      const a = SettingsEntity(userId: 'u1', autoBackup: false);
      const b = SettingsEntity(userId: 'u1', autoBackup: false);
      expect(a, b);
    });
  });

  group('ThemeModeSetting', () {
    test('round-trips through string', () {
      for (final t in ThemeModeSetting.values) {
        expect(ThemeModeSettingX.fromString(t.string), t);
      }
    });

    test('unknown string falls back to system', () {
      expect(ThemeModeSettingX.fromString('bogus'), ThemeModeSetting.system);
    });
  });
}
