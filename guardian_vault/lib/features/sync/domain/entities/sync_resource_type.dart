/// Resource types that the sync engine handles.
///
/// One enum per backup module (Phase 5+). Phase 4 only declares the enum
/// and the worker interface; concrete workers are added per-phase.
library;

enum SyncResourceType {
  photo,
  video,
  contact,
  callLog,
  location,
}

extension SyncResourceTypeX on SyncResourceType {
  String get string => switch (this) {
        SyncResourceType.photo => 'photo',
        SyncResourceType.video => 'video',
        SyncResourceType.contact => 'contact',
        SyncResourceType.callLog => 'call_log',
        SyncResourceType.location => 'location',
      };

  static SyncResourceType fromString(String s) {
    return switch (s) {
      'photo' => SyncResourceType.photo,
      'video' => SyncResourceType.video,
      'contact' => SyncResourceType.contact,
      'call_log' => SyncResourceType.callLog,
      'location' => SyncResourceType.location,
      _ => throw ArgumentError('Unknown SyncResourceType: $s'),
    };
  }
}
