/// Device registration screen.
///
/// Shows during onboarding when no local device is registered.
/// Pre-fills the device name (manufacturer + model) and lets the
/// user edit before submitting.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../providers/device_providers.dart';

class DeviceRegistrationScreen extends ConsumerStatefulWidget {
  const DeviceRegistrationScreen({super.key});

  @override
  ConsumerState<DeviceRegistrationScreen> createState() =>
      _DeviceRegistrationScreenState();
}

class _DeviceRegistrationScreenState
    extends ConsumerState<DeviceRegistrationScreen> {
  final _nameCtrl = TextEditingController();
  bool _busy = false;
  bool _initialised = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    await ref.read(deviceStateProvider.notifier).register();
    if (!mounted) return;
    setState(() => _busy = false);

    final state = ref.read(deviceStateProvider);
    if (state.hasValue && state.value != null) {
      // Override name if user changed it (best-effort — Phase 3 will add
      // a full update-name usecase).
      if (!mounted) return;
      context.go(AppRoutes.permissionsOnboarding);
    } else if (state.hasError) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not register this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(deviceStateProvider);

    // Pre-fill device name once the device info is available.
    if (!_initialised) {
      deviceState.whenData((d) {
        if (d != null && _nameCtrl.text.isEmpty) {
          _nameCtrl.text = d.deviceName;
          _initialised = true;
        }
      });
      // Default placeholder name while loading.
      if (!_initialised && _nameCtrl.text.isEmpty) {
        _nameCtrl.text = 'My Android device';
        _initialised = true;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register this device'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.devices_other,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Register this device',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Guardian Vault attributes every backup to a device. '
                    'Give this phone a name you\'ll recognise later.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Device name',
                      prefixIcon: Icon(Icons.label_outline),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Register device'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => context.go(AppRoutes.dashboard),
                    child: const Text('Skip for now'),
                  ),
                  if (deviceState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        'Error: ${deviceState.error}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
