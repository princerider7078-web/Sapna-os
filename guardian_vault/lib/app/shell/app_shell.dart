/// Main navigation shell — Material 3 NavigationBar with 5 tabs.
///
/// Phase 3 only fully implements the Dashboard tab. Photos / Sync / Logs /
/// Settings will land in their respective phases; until then they show
/// a "coming in Phase X" placeholder.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/permissions/presentation/screens/permission_onboarding_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});
  final Widget child;
  final int currentIndex;

  const AppShell.indexed({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  Widget build(BuildContext context) {
    // We use a SimpleHiddenRouter pattern: the shell is rendered by the
    // router via ShellRoute, and the active index comes from the location.
    // For Phase 3 simplicity we just render a Scaffold with NavRail on
    // wide screens and BottomNavigationBar on narrow.
    return widget.child;
  }
}

/// Holder for navigation destinations. Phase 3 renders Dashboard + 4
/// placeholders. Phase 5+ replaces placeholders.
class NavDestinations {
  static const List<NavigationDestination> all = [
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
  ];
}

/// The Dashboard tab. (Other tabs are routes added per-phase.)
class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const DashboardScreen();
  }
}
