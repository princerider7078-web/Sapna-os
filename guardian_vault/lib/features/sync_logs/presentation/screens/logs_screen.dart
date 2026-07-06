/// Sync logs screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../providers/sync_log_providers.dart';

class LogsScreen extends ConsumerWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(syncLogsListProvider(0));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(syncLogsListProvider),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 3,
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
      body: logs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load logs: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No sync activity yet'),
                  Text('Run a sync to see logs here'),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final log = list[i];
              final (color, icon) = _statusVisual(log.status);
              return ListTile(
                leading: Icon(icon, color: color),
                title: Text('${log.activity}${log.resourceType != null ? ' · ${log.resourceType}' : ''}'),
                subtitle: Text(DateFormat.yMd().add_jm().format(log.createdAt.toLocal())),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(log.status,
                      style: TextStyle(color: color, fontSize: 12)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  (Color, IconData) _statusVisual(String s) => switch (s) {
        'success' => (Colors.green, Icons.check_circle_outline),
        'failed' => (Colors.red, Icons.error_outline),
        'skipped' => (Colors.orange, Icons.skip_next),
        _ => (Colors.grey, Icons.info_outline),
      };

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
      case 4:
        context.go(AppRoutes.settings);
        break;
    }
  }
}
