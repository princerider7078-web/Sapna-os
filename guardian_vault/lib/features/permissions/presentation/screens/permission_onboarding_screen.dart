/// Permission onboarding screen.
///
/// Lists all permissions, lets the user grant / skip / open Settings
/// individually. PRD §11 — app must never crash on denial; each
/// permission is independently grantable.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../domain/entities/permission_entity.dart';
import '../../providers/permission_providers.dart';
import '../widgets/permission_tile.dart';

class PermissionOnboardingScreen extends ConsumerWidget {
  const PermissionOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(permissionStateProvider);

    // Show the high-stakes / required permissions first, optional last.
    final ordered = AppPermission.values.toList()
      ..sort((a, b) => _priority(a).compareTo(_priority(b)));

    final grantedCount =
        state.values.where((e) => e.isUsable).length;
    final total = AppPermission.values.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set up permissions'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: grantedCount / total,
              minHeight: 6,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Grant the permissions you want to back up. '
                      'You can skip any of them — features you skip '
                      'will simply be disabled, no crashes.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: ordered.length,
                itemBuilder: (context, i) {
                  final p = ordered[i];
                  final entity = state[p]!;
                  return PermissionTile(
                    entity: entity,
                    onRequest: () => ref
                        .read(permissionStateProvider.notifier)
                        .request(p),
                    onOpenSettings: () => ref
                        .read(permissionStateProvider.notifier)
                        .openAppSettings(),
                    onSkip: () => ref
                        .read(permissionStateProvider.notifier)
                        .markSkipped(p),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => context.go(AppRoutes.dashboard),
                    child: const Text('Skip all'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: grantedCount > 0
                        ? () => context.go(AppRoutes.dashboard)
                        : null,
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Lower number = higher priority / required.
  int _priority(AppPermission p) {
    switch (p) {
      case AppPermission.photos:
      case AppPermission.videos:
        return 0;
      case AppPermission.contacts:
        return 1;
      case AppPermission.callLog:
        return 2;
      case AppPermission.notifications:
        return 3;
      case AppPermission.batteryOptimization:
        return 4;
      case AppPermission.locationForeground:
        return 5;
      case AppPermission.locationBackground:
        return 6;
      case AppPermission.autoStart:
        return 7;
    }
  }
}
