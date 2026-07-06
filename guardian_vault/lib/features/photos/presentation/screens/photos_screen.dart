/// Photos gallery screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../providers/photo_providers.dart';

class PhotosScreen extends ConsumerStatefulWidget {
  const PhotosScreen({super.key});

  @override
  ConsumerState<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends ConsumerState<PhotosScreen> {
  int _page = 0;
  bool _scanning = false;
  String? _scanMessage;

  @override
  Widget build(BuildContext context) {
    final photos = ref.watch(photosListProvider(_page));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photos'),
        actions: [
          IconButton(
            icon: _scanning
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: _scanning ? null : _scan,
            tooltip: 'Scan gallery',
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (i) => _nav(i),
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
      body: Column(
        children: [
          if (_scanMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Text(_scanMessage!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer)),
            ),
          Expanded(
            child: photos.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load photos:\n$e',
                      textAlign: TextAlign.center),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const _EmptyState();
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(4),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // For Phase 5 we use an icon placeholder; real
                          // thumbnail rendering would fetch a signed URL
                          // and load it via cached_network_image.
                          Container(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.photo, size: 32),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              color: Colors.black.withOpacity(0.5),
                              child: Text(
                                p.fileName,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (photos.hasValue && photos.value!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _page > 0
                        ? () => setState(() => _page--)
                        : null,
                    child: const Text('Prev'),
                  ),
                  Text('Page ${_page + 1}'),
                  TextButton(
                    onPressed: () => setState(() => _page++),
                    child: const Text('Next'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _scanMessage = null;
    });
    final usecase = ref.read(scanAndEnqueuePhotosUsecaseProvider);
    final result = await usecase();
    if (!mounted) return;
    setState(() {
      _scanning = false;
      result.fold(
        (f) => _scanMessage = 'Scan failed: ${f.message}',
        (n) => _scanMessage = n == 0
            ? 'No new photos found.'
            : '$n new photo(s) enqueued. Sync engine will upload them.',
      );
    });
    // Refresh the list.
    ref.invalidate(photosListProvider);
  }

  void _nav(int i) {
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_library_outlined,
                size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text('No photos backed up yet',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Tap the refresh icon in the top-right to scan your gallery '
              'and enqueue new photos for backup.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
