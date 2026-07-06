/// Dashboard screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../devices/providers/device_providers.dart';
import '../../../permissions/providers/permission_providers.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../providers/dashboard_providers.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final device = ref.watch(deviceStateProvider).valueOrNull;
    final permissions = ref.watch(permissionStateProvider);

    final grantedPerms = permissions.values.where((e) => e.isUsable).length;
    final totalPerms = permissions.length;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardStatsProvider);
        await ref.read(dashboardStatsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting + last sync
          _HeaderCard(
            title: 'Welcome back',
            subtitle: device != null
                ? 'Device: ${device.deviceName}'
                : 'No device registered',
            lastSync: stats.valueOrNull?.lastSyncAt,
          ),
          const SizedBox(height: 16),

          // Counts grid
          stats.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _ErrorCard(message: e.toString()),
            data: (s) => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                StatCard(
                  icon: Icons.photo_outlined,
                  label: 'Photos',
                  value: _fmt(s.photoCount),
                  subtitle: s.pendingUploadCount > 0
                      ? '${s.pendingUploadCount} pending'
                      : 'All synced',
                ),
                StatCard(
                  icon: Icons.video_library_outlined,
                  label: 'Videos',
                  value: _fmt(s.videoCount),
                ),
                StatCard(
                  icon: Icons.contact_page_outlined,
                  label: 'Contacts',
                  value: _fmt(s.contactCount),
                ),
                StatCard(
                  icon: Icons.phone_in_talk_outlined,
                  label: 'Call logs',
                  value: _fmt(s.callLogCount),
                ),
                StatCard(
                  icon: Icons.location_on_outlined,
                  label: 'Location pts',
                  value: _fmt(s.locationPointCount),
                ),
                StatCard(
                  icon: Icons.cloud_sync,
                  label: 'Upload queue',
                  value: _fmt(s.pendingUploadCount),
                  subtitle: s.failedUploadCount > 0
                      ? '${s.failedUploadCount} failed'
                      : 'No failures',
                  accentColor: s.failedUploadCount > 0
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Permissions summary
          _SectionCard(
            title: 'Permissions',
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: totalPerms == 0 ? 0 : grantedPerms / totalPerms,
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Text('$grantedPerms / $totalPerms granted'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Device info
          if (device != null)
            _SectionCard(
              title: 'This device',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _kv('Name', device.deviceName),
                  _kv('Model', device.deviceModel ?? '—'),
                  _kv('OS', device.osVersion ?? '—'),
                  _kv('Manufacturer', device.manufacturer ?? '—'),
                  _kv(
                    'Registered',
                    device.registeredAt == null
                        ? '—'
                        : DateFormat.yMd().add_jm().format(
                            device.registeredAt!.toLocal(),
                          ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n < 1000) return n.toString();
    if (n < 1000000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(k,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
            Expanded(child: Text(v)),
          ],
        ),
      );
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.title, required this.subtitle, this.lastSync});
  final String title;
  final String subtitle;
  final DateTime? lastSync;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Icon(Icons.shield,
                size: 40, color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Could not load stats.\n$message',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
