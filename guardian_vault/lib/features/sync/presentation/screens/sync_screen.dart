/// Sync engine status screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../providers/sync_providers.dart';
import '../../domain/entities/sync_engine_state.dart';

class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncEngineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sync engine')),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        onDestinationSelected: (i) => _nav(context, i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Photos',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync),
            label: 'Sync',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            selectedIcon: Icon(Icons.list),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusCard(state: state),
          const SizedBox(height: 16),
          _ActionsRow(state: state, ref: ref),
          const SizedBox(height: 16),
          _StatsCard(state: state),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How sync works',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    '• Backup modules (Photos, Videos, Contacts, Calls, '
                    'Location) enqueue items when they detect new data.\n'
                    '• The engine processes items in priority order.\n'
                    '• Failed items retry with exponential backoff.\n'
                    '• All items persist in Isar — they survive app restarts.\n'
                    '• The engine auto-pauses when offline and resumes when '
                    'network returns.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _nav(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        context.go(AppRoutes.photos);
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

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});
  final SyncEngineState state;

  @override
  Widget build(BuildContext context) {
    final (color, label, icon) = switch (state.status) {
      SyncEngineStatus.idle => (
          Colors.green,
          'Idle',
          Icons.check_circle,
        ),
      SyncEngineStatus.running => (
          Colors.blue,
          'Running',
          Icons.sync,
        ),
      SyncEngineStatus.paused => (
          Colors.orange,
          'Paused (offline)',
          Icons.pause_circle,
        ),
      SyncEngineStatus.error => (
          Colors.red,
          'Error',
          Icons.error,
        ),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: color, size: 48),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Engine status',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text(label,
                      style: Theme.of(context).textTheme.headlineSmall),
                  if (state.lastError != null)
                    Text(
                      state.lastError!,
                      style: TextStyle(color: color, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionsRow extends StatelessWidget {
  const _ActionsRow({required this.state, required this.ref});
  final SyncEngineState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Run now'),
            onPressed: () => ref.read(syncEngineProvider.notifier).runOnce(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.timer),
            label: const Text('Auto (60s)'),
            onPressed: () => ref
                .read(syncEngineProvider.notifier)
                .startPeriodic(),
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.state});
  final SyncEngineState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Queue stats',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _row('Pending', state.pendingCount),
            _row('Failed', state.failedCount),
            _row('Processed (last run)', state.processedThisRun),
            if (state.lastRunAt != null)
              _row('Last run', _fmt(state.lastRunAt!)),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, int value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

  Widget _row2(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

  // ignore: unused_element
  Widget _rowLabel(String label, dynamic value) =>
      value is int ? _row(label, value) : _row2(label, value as String);

  String _fmt(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}
