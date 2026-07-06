/// Settings screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../auth/providers/auth_state.dart';
import '../../domain/entities/settings_entity.dart';
import '../../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 4,
        onDestinationSelected: (i) => _nav(context, i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.photo_library_outlined),
              selectedIcon: Icon(Icons.photo_library), label: 'Photos'),
          NavigationDestination(
              icon: Icon(Icons.sync_outlined),
              selectedIcon: Icon(Icons.sync), label: 'Sync'),
          NavigationDestination(
              icon: Icon(Icons.list_alt),
              selectedIcon: Icon(Icons.list), label: 'Logs'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load settings: $e')),
        data: (s) => ListView(
          children: [
            _SectionTitle('Backup'),
            SwitchListTile(
              secondary: const Icon(Icons.backup_outlined),
              title: const Text('Auto backup'),
              subtitle: const Text('Automatically enqueue new photos, videos, etc.'),
              value: s.autoBackup,
              onChanged: (v) => ref
                  .read(settingsStateProvider.notifier)
                  .updateField(autoBackup: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.wifi),
              title: const Text('WiFi only'),
              subtitle: const Text('Don\'t sync on mobile data'),
              value: s.wifiOnly,
              onChanged: (v) => ref
                  .read(settingsStateProvider.notifier)
                  .updateField(wifiOnly: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.cell_tower),
              title: const Text('Allow mobile data'),
              subtitle: const Text('Sync over cellular when WiFi unavailable'),
              value: s.mobileDataAllowed,
              onChanged: (v) => ref
                  .read(settingsStateProvider.notifier)
                  .updateField(mobileDataAllowed: v),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Sync frequency'),
              subtitle: Text(_fmtFrequency(s.syncFrequencySec)),
              trailing: DropdownButton<int>(
                value: s.syncFrequencySec,
                items: const [
                  DropdownMenuItem(value: 900, child: Text('15 min')),
                  DropdownMenuItem(value: 1800, child: Text('30 min')),
                  DropdownMenuItem(value: 3600, child: Text('1 hour')),
                  DropdownMenuItem(value: 21600, child: Text('6 hours')),
                  DropdownMenuItem(value: 43200, child: Text('12 hours')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    ref
                        .read(settingsStateProvider.notifier)
                        .updateField(syncFrequencySec: v);
                  }
                },
              ),
            ),
            const Divider(),
            _SectionTitle('Appearance'),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Theme'),
              trailing: DropdownButton<ThemeModeSetting>(
                value: s.themeMode,
                items: const [
                  DropdownMenuItem(
                      value: ThemeModeSetting.system, child: Text('System')),
                  DropdownMenuItem(
                      value: ThemeModeSetting.light, child: Text('Light')),
                  DropdownMenuItem(
                      value: ThemeModeSetting.dark, child: Text('Dark')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    ref
                        .read(settingsStateProvider.notifier)
                        .updateField(themeMode: v);
                  }
                },
              ),
            ),
            const Divider(),
            _SectionTitle('Notifications'),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Enable notifications'),
              subtitle: const Text('Backup success / failure alerts'),
              value: s.notificationsEnabled,
              onChanged: (v) => ref
                  .read(settingsStateProvider.notifier)
                  .updateField(notificationsEnabled: v),
            ),
            const Divider(),
            _SectionTitle('Account'),
            ListTile(
              leading: const Icon(Icons.phone_android_outlined),
              title: const Text('Permissions'),
              subtitle: const Text('Manage app permissions'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.permissionsOnboarding),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout',
                  style: TextStyle(color: Colors.red)),
              onTap: () => _confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtFrequency(int sec) {
    if (sec < 3600) return '${sec ~/ 60} minutes';
    if (sec < 86400) return '${sec ~/ 3600} hour(s)';
    return '${sec ~/ 86400} day(s)';
  }

  void _nav(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        context.go(AppRoutes.photos);
        break;
      case 2:
        context.go(AppRoutes.sync);
        break;
      case 3:
        context.go(AppRoutes.logs);
        break;
    }
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
            'You will be signed out. Local cached data stays on this device.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authStateProvider.notifier).logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
