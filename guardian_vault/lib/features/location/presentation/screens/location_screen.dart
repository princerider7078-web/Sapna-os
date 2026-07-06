/// Location screen — list + manual capture button.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../providers/location_providers.dart';

class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(locationsListProvider(0));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location history'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () async {
              final usecase =
                  ref.read(captureAndEnqueueLocationUsecaseProvider);
              final result = await usecase();
              result.fold(
                (f) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Capture failed: ${f.message}')),
                ),
                (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Location captured.')),
                  );
                  ref.invalidate(locationsListProvider);
                },
              );
            },
            tooltip: 'Capture current location',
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
      body: points.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No location points yet'),
                  Text('Tap the crosshair icon to capture your location.'),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final p = list[i];
              return ListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(
                    '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}'),
                subtitle: Text(
                  '${p.source} · ${DateFormat.yMd().add_jm().format(p.capturedAt.toLocal())}'
                  '${p.accuracyM != null ? ' · ±${p.accuracyM!.toStringAsFixed(0)}m' : ''}',
                ),
              );
            },
          );
        },
      ),
    );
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
