/// Call history screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../domain/entities/call_log_entity.dart';
import '../../providers/call_log_providers.dart';

class CallsScreen extends ConsumerWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(callLogsListProvider(0));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Call history'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await ref.read(scanAndEnqueueCallLogsUsecaseProvider)();
              ref.invalidate(callLogsListProvider);
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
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
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_in_talk_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No call history backed up yet'),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final log = list[i];
              final (icon, color) = _typeVisual(log.callType);
              return ListTile(
                leading: Icon(icon, color: color),
                title: Text(log.contactName ?? log.phoneNumber),
                subtitle: Text(
                  '${log.callType.string} · ${log.phoneNumber} · '
                  '${DateFormat.yMd().add_jm().format(log.occurredAt.toLocal())}',
                ),
                trailing: log.durationSec > 0
                    ? Text(_fmtDuration(log.durationSec))
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  (IconData, Color) _typeVisual(CallType t) => switch (t) {
        CallType.incoming =>
          (Icons.call_received, Colors.green),
        CallType.outgoing =>
          (Icons.call_made, Colors.blue),
        CallType.missed =>
          (Icons.call_missed, Colors.red),
        CallType.rejected =>
          (Icons.call_end, Colors.orange),
        CallType.blocked =>
          (Icons.block, Colors.grey),
      };

  String _fmtDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _nav(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 2:
        context.go(AppRoutes.sync);
        break;
      case 3:
        context.go(AppRoutes.logs);
        break;
      case 4:
        context.go(AppRoutes.settings);
        break;
    }
  }
}
