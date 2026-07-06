/// Isar database provider.
///
/// Schemas registered:
///   - Phase 2: [DeviceModel]
///   - Phase 4: [UploadQueueItem]
///   - Phase 5+: PhotoModel, VideoModel, ContactModel, CallLogModel, LocationModel (pending)
///
/// PRD §19 — Local Database Design (Isar).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'isar_schemas/device_model.dart';
import 'isar_schemas/upload_queue_item.dart';

final isarProvider = FutureProvider<Isar>((ref) async {
  return initIsar();
});

Future<Isar> initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [
      DeviceModelSchema,
      UploadQueueItemSchema,
    ],
    directory: dir.path,
    inspector: true,
  );
}
