/// GoRouter configuration with auth + device-aware redirects.
///
/// Phase 10: Photos / Videos / Contacts / Calls / Locations / Sync / Logs /
/// Settings routes all live now. No more "coming soon" placeholders.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/providers/auth_state.dart';
import '../features/calls/presentation/screens/calls_screen.dart';
import '../features/contacts/presentation/screens/contacts_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/devices/presentation/screens/device_registration_screen.dart';
import '../features/devices/providers/device_providers.dart';
import '../features/location/presentation/screens/location_screen.dart';
import '../features/permissions/presentation/screens/permission_onboarding_screen.dart';
import '../features/photos/presentation/screens/photos_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/sync/presentation/screens/sync_screen.dart';
import '../features/sync_logs/presentation/screens/logs_screen.dart';
import '../features/videos/presentation/screens/videos_screen.dart';

/// Named routes — single source of truth.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String deviceRegistration = '/onboarding/device';
  static const String permissionsOnboarding = '/onboarding/permissions';
  static const String dashboard = '/dashboard';
  static const String photos = '/photos';
  static const String videos = '/videos';
  static const String contacts = '/contacts';
  static const String calls = '/calls';
  static const String location = '/location';
  static const String sync = '/sync';
  static const String logs = '/logs';
  static const String settings = '/settings';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authStateProvider, (_, _) => refresh.value++);
  ref.listen<AsyncValue>(deviceStateProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final location = state.uri.path;
      final isAuthRoute = location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword;
      final isOnboardingRoute = location == AppRoutes.deviceRegistration ||
          location == AppRoutes.permissionsOnboarding;

      if (auth is AuthStateInitial || auth is AuthStateLoading) {
        if (location != AppRoutes.splash) return AppRoutes.splash;
        return null;
      }

      if (auth is AuthStateUnauthenticated || auth is AuthStateError) {
        if (isAuthRoute) return null;
        return AppRoutes.login;
      }

      if (auth is AuthStateAuthenticated) {
        final device = ref.read(deviceStateProvider);

        if (device.isLoading) {
          if (location != AppRoutes.splash) return AppRoutes.splash;
          return null;
        }

        final hasDevice = device.valueOrNull != null;

        if (!hasDevice) {
          if (location == AppRoutes.deviceRegistration) return null;
          return AppRoutes.deviceRegistration;
        }

        if (location == AppRoutes.deviceRegistration) {
          return AppRoutes.permissionsOnboarding;
        }

        if (isAuthRoute || location == AppRoutes.splash) {
          return AppRoutes.dashboard;
        }

        return null;
      }

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.login,
          builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.register,
          builder: (context, state) => const RegisterScreen()),
      GoRoute(path: AppRoutes.forgotPassword,
          builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: AppRoutes.deviceRegistration,
          builder: (context, state) => const DeviceRegistrationScreen()),
      GoRoute(path: AppRoutes.permissionsOnboarding,
          builder: (context, state) => const PermissionOnboardingScreen()),
      GoRoute(path: AppRoutes.dashboard,
          builder: (context, state) => const _DashboardWithNav()),
      GoRoute(path: AppRoutes.photos,
          builder: (context, state) => const PhotosScreen()),
      GoRoute(path: AppRoutes.videos,
          builder: (context, state) => const VideosScreen()),
      GoRoute(path: AppRoutes.contacts,
          builder: (context, state) => const ContactsScreen()),
      GoRoute(path: AppRoutes.calls,
          builder: (context, state) => const CallsScreen()),
      GoRoute(path: AppRoutes.location,
          builder: (context, state) => const LocationScreen()),
      GoRoute(path: AppRoutes.sync,
          builder: (context, state) => const SyncScreen()),
      GoRoute(path: AppRoutes.logs,
          builder: (context, state) => const LogsScreen()),
      GoRoute(path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen()),
    ],
  );
});

class _DashboardWithNav extends ConsumerWidget {
  const _DashboardWithNav();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: const DashboardScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) {
          switch (i) {
            case 0: context.go(AppRoutes.dashboard); break;
            case 1: context.go(AppRoutes.photos); break;
            case 2: context.go(AppRoutes.sync); break;
            case 3: context.go(AppRoutes.logs); break;
            case 4: context.go(AppRoutes.settings); break;
          }
        },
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
    );
  }
}
