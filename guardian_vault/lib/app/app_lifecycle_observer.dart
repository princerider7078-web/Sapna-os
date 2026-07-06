/// App lifecycle observer.
///
/// Calls `DeviceRepository.heartbeat()` on AppLifecycleState.resumed so
/// the dashboard's "last_seen_at" stays fresh.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/devices/providers/device_providers.dart';

class AppLifecycleObserver extends ConsumerStatefulWidget
    with WidgetsBindingObserver {
  const AppLifecycleObserver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLifecycleObserver> createState() =>
      _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<AppLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Best-effort heartbeat. Non-blocking.
      Future.microtask(() async {
        try {
          final notifier = ref.read(deviceStateProvider.notifier);
          await notifier.heartbeat();
        } on Object catch (_) {
          // swallow — best-effort
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
