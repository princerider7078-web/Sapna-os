# Phase 2 — Module Documentation: Permission Manager + Device Registration

## 1. Module Overview

Phase 2 builds the two onboarding flows that every backup module depends on:

- **Permission Manager** — Requests each Android runtime permission individually (photos, videos, contacts, call log, location, notifications, battery optimization, auto-start). Tracks state per permission, supports skip, supports deep-link to system Settings when permanently denied. Never crashes on denial.
- **Device Registration** — Registers this Android device with the Supabase `devices` table on first login. Caches the device UUID in Isar so the sync engine (Phase 4) can attribute uploads.

After Phase 2, an authenticated user with a registered device lands on the dashboard placeholder (Phase 3 will replace it).

## 2. Folder Structure

```
guardian_vault/
├── android/app/src/main/AndroidManifest.xml   [modified: +READ_MEDIA_VISUAL_USER_SELECTED]
├── lib/
│   ├── app/router.dart                          [modified: +device/permission routes + redirect logic]
│   ├── core/storage/
│   │   ├── isar_provider.dart                   [modified: +DeviceModelSchema]
│   │   └── isar_schemas/
│   │       └── device_model.dart                [NEW — Isar @collection]
│   └── features/
│       ├── permissions/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   ├── permission_local_data_source.dart
│       │   │   │   └── permission_system_data_source.dart
│       │   │   ├── models/permission_mapper.dart
│       │   │   └── repositories/permission_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/permission_entity.dart
│       │   │   ├── repositories/permission_repository.dart
│       │   │   └── usecases/
│       │   │       ├── check_permission_usecase.dart
│       │   │       ├── request_permission_usecase.dart
│       │   │       ├── check_all_permissions_usecase.dart
│       │   │       └── open_app_settings_usecase.dart
│       │   ├── presentation/
│       │   │   ├── screens/permission_onboarding_screen.dart
│       │   │   └── widgets/permission_tile.dart
│       │   └── providers/permission_providers.dart
│       └── devices/
│           ├── data/
│           │   ├── datasources/
│           │   │   ├── device_local_data_source.dart   [Isar]
│           │   │   └── device_remote_data_source.dart  [Supabase]
│           │   ├── models/device_mapper.dart
│           │   └── repositories/device_repository_impl.dart
│           ├── domain/
│           │   ├── entities/device_entity.dart
│           │   ├── repositories/device_repository.dart
│           │   └── usecases/
│           │       ├── register_device_usecase.dart
│           │       ├── get_current_device_usecase.dart
│           │       └── update_device_last_seen_usecase.dart
│           ├── presentation/screens/device_registration_screen.dart
│           └── providers/device_providers.dart
├── test/features/
│   ├── permissions/
│   │   ├── permission_mapper_test.dart
│   │   └── permission_repository_test.dart
│   └── devices/
│       └── device_entity_test.dart
├── scripts/verify_backend.sh   [NEW — verifies SQL applied]
├── supabase/MASTER_SETUP.sql   [NEW — combined SQL for Studio paste]
└── docs/phase2_permissions_devices.md
```

## 3. File List (Phase 2)

### Modified (4)
- `pubspec.yaml` — added `permission_handler`, `device_info_plus`, `app_settings`, `shared_preferences`
- `android/app/src/main/AndroidManifest.xml` — added `READ_MEDIA_VISUAL_USER_SELECTED` (Android 14)
- `lib/core/storage/isar_provider.dart` — registered `DeviceModelSchema`
- `lib/app/router.dart` — added `/onboarding/device` + `/onboarding/permissions` + device-aware redirect

### New — Permissions feature (12)
- `lib/features/permissions/domain/entities/permission_entity.dart`
- `lib/features/permissions/domain/repositories/permission_repository.dart`
- `lib/features/permissions/domain/usecases/check_permission_usecase.dart`
- `lib/features/permissions/domain/usecases/request_permission_usecase.dart`
- `lib/features/permissions/domain/usecases/check_all_permissions_usecase.dart`
- `lib/features/permissions/domain/usecases/open_app_settings_usecase.dart`
- `lib/features/permissions/data/models/permission_mapper.dart`
- `lib/features/permissions/data/datasources/permission_system_data_source.dart`
- `lib/features/permissions/data/datasources/permission_local_data_source.dart`
- `lib/features/permissions/data/repositories/permission_repository_impl.dart`
- `lib/features/permissions/presentation/screens/permission_onboarding_screen.dart`
- `lib/features/permissions/presentation/widgets/permission_tile.dart`
- `lib/features/permissions/providers/permission_providers.dart`

### New — Devices feature (10)
- `lib/features/devices/domain/entities/device_entity.dart`
- `lib/features/devices/domain/repositories/device_repository.dart`
- `lib/features/devices/domain/usecases/register_device_usecase.dart`
- `lib/features/devices/domain/usecases/get_current_device_usecase.dart`
- `lib/features/devices/domain/usecases/update_device_last_seen_usecase.dart`
- `lib/features/devices/data/models/device_mapper.dart`
- `lib/features/devices/data/datasources/device_remote_data_source.dart`
- `lib/features/devices/data/datasources/device_local_data_source.dart`
- `lib/features/devices/data/repositories/device_repository_impl.dart`
- `lib/features/devices/presentation/screens/device_registration_screen.dart`
- `lib/features/devices/providers/device_providers.dart`

### New — Isar schema (1)
- `lib/core/storage/isar_schemas/device_model.dart`

### New — Tests (3)
- `test/features/permissions/permission_mapper_test.dart`
- `test/features/permissions/permission_repository_test.dart`
- `test/features/devices/device_entity_test.dart`

### New — Backend ops (2)
- `supabase/MASTER_SETUP.sql` — combined SQL for Studio paste
- `scripts/verify_backend.sh` — bash script to verify backend via REST API

### New — Config (1)
- `.env` — live Supabase URL + publishable key (gitignored)

## 4. Responsibilities

| Layer | Responsibility |
|---|---|
| `PermissionEntity` + `PermissionStatusKind` | Pure-Dart model of permission state |
| `PermissionMapper` | Maps `permission_handler`'s `Permission` / `PermissionStatus` ↔ our domain types |
| `PermissionSystemDataSource` | Talks to Android runtime permission API via `permission_handler`; deep-links to Settings via `app_settings` |
| `PermissionLocalDataSource` | Persists "skipped" set + last-checked timestamps to `shared_preferences` |
| `PermissionRepositoryImpl` | Coordinates system + local; converts exceptions → Failures; clears skipped flag on grant |
| `PermissionStateNotifier` | Single source of truth for all permission states; UI subscribes via `permissionStateProvider` |
| `DeviceEntity` | Pure-Dart device model |
| `DeviceMapper` | Maps between Supabase row, Isar `DeviceModel`, domain `DeviceEntity` |
| `DeviceRemoteDataSource` | Talks to Supabase `devices` table (insert, fetch active, heartbeat, deactivate) |
| `DeviceLocalDataSource` | Singleton Isar row (id=1) for current device; survives app restart |
| `DeviceRepositoryImpl` | Coordinates Android `DeviceInfoPlugin` + Supabase + Isar; user-id guard |
| `DeviceStateNotifier` | AsyncValue<DeviceEntity?> — null until registered |
| Router | Redirect: unauth→login; auth+no-device→device registration; auth+device→dashboard |

## 5. Data Flow — Permission Request

```
User taps "Allow" on PermissionTile
      │
      ▼
PermissionStateNotifier.request(p)
      │
      ▼
RequestPermissionUsecase → PermissionRepository.request(p)
      │
      ▼
PermissionSystemDataSource.request(p)
      │  calls permission_handler.Permission.request()
      │  OS shows dialog (or returns immediately if already granted/denied)
      ▼
PermissionStatus → mapped to PermissionStatusKind
      │
      ▼
if granted → PermissionLocalDataSource.clearSkipped(p)
      │
      ▼
PermissionLocalDataSource.setLastCheckedAt(p, now)
      │
      ▼
Right(PermissionEntity)
      │
      ▼
PermissionStateNotifier updates state map
      │
      ▼
PermissionTile rebuilds → shows ✓
```

## 6. Data Flow — Device Registration

```
Login successful → AuthStateAuthenticated
      │
      ▼
Router redirect: device.isLoading? stay on splash
      │
      ▼  device state loads
      │
      ├─ valueOrNull != null → dashboard
      │
      ▼  valueOrNull == null
DeviceRegistrationScreen
      │
      ▼  User edits name + taps "Register"
DeviceStateNotifier.register()
      │
      ▼
RegisterDeviceUsecase → DeviceRepository.register()
      │
      ├─ currentUserId empty? → Left(UnknownFailure('Not authenticated'))
      ├─ NetworkInfo offline? → Left(NetworkFailure)
      │
      ▼  online + authenticated
DeviceInfoPlugin.androidInfo
      │  returns model, OS version, manufacturer
      ▼
DeviceRemoteDataSource.insert(...)
      │  POST to Supabase 'devices' (RLS auto-filters on user_id)
      ▼
returns row with server-assigned UUID
      │
      ▼
DeviceLocalDataSource.upsert(DeviceModel singleton row, id=1)
      │
      ▼
Right(DeviceEntity)
      │
      ▼
DeviceStateNotifier state = AsyncValue.data(device)
      │
      ▼
Router redirect: → permissions onboarding
```

## 7. Local Database Flow (Isar)

Phase 2 introduces the first Isar collection — `DeviceModel`:

```dart
@collection
class DeviceModel {
  final int id = 1;           // singleton
  @Index(unique: true) final String deviceId;  // Supabase UUID
  @Index() final String userId;
  String deviceName;
  String? deviceModel, osVersion, manufacturer;
  bool isActive;
  DateTime? registeredAt, lastSeenAt;
}
```

- Singleton row (id = 1). Only one device per app install.
- All writes are wrapped in `isar.writeTxn(() async { ... })`.
- On `register()` — `upsert(DeviceModel(...))`.
- On `heartbeat()` — `touchLastSeen(now)` updates a single field.
- On `unregister()` — `delete(1)`.

`isar_generator` will produce `device_model.g.dart` at build time. Until then the `.g.dart` file is missing — running `flutter pub run build_runner build` generates it.

## 8. API Flow

| Action | Supabase call | Method |
|---|---|---|
| Register device | `from('devices').insert({...}).select().single()` | POST |
| Fetch active device | `from('devices').select().eq('user_id', uid).eq('is_active', true).order('created_at', desc).limit(1).maybeSingle()` | GET |
| Heartbeat | `from('devices').update({'last_seen_at': now}).eq('id', deviceId)` | PATCH |
| Deactivate | `from('devices').update({'is_active': false}).eq('id', deviceId)` | PATCH |

All calls are auto-scoped by RLS — server enforces `auth.uid() = user_id` regardless of client.

## 9. Sync Flow

Phase 2 has no sync engine yet (Phase 4). The only "sync" is the device registration + heartbeat:
- **Register** — one-time POST on first login after registration.
- **Heartbeat** — `last_seen_at` update; called from app lifecycle hook (Phase 3 wires `WidgetsBindingObserver`).

## 10. Error Flow

| Scenario | Behaviour |
|---|---|
| Permission denied | `PermissionEntity.status = denied`; UI shows "Allow" button again |
| Permission permanently denied | UI shows "Open Settings" button → deep-link via `app_settings` |
| Auto-start permission | `status = notApplicable`; UI shows "Not applicable" chip |
| Device registration offline | `Left(NetworkFailure)`; UI shows SnackBar; user can retry |
| Device registration not authenticated | `Left(UnknownFailure('Not authenticated'))` — should never happen (router guard), but defensive |
| Supabase RLS violation | `PostgrestException` → `DatabaseException` → `ServerFailure` |
| Isar write failure | `DatabaseException` → `ServerFailure` |
| Unknown error | `UnknownFailure` with cause + stack trace logged via `AppLogger.e` |

## 11. Testing Checklist

| Area | Test | Status |
|---|---|---|
| PermissionMapper | `toDomain` maps all 6 PermissionStatus values correctly | ✅ `permission_mapper_test.dart` |
| PermissionMapper | `toPlatform` maps each AppPermission correctly | ✅ |
| PermissionEntity | `isUsable` true for granted / notApplicable, false for denied / skipped | ✅ |
| PermissionEntity | `copyWith` preserves permission field | ✅ |
| PermissionRepository | `check` returns entity with correct status | ✅ `permission_repository_test.dart` |
| PermissionRepository | `check` returns UnknownFailure when system throws | ✅ |
| PermissionRepository | `check(autoStart)` returns notApplicable | ✅ |
| PermissionRepository | `request` clears skipped flag when granted | ✅ |
| PermissionRepository | `request` does NOT clear skipped when denied | ✅ |
| PermissionRepository | `markSkipped` delegates to local | ✅ |
| DeviceEntity | `copyWith` preserves unspecified fields | ✅ `device_entity_test.dart` |
| DeviceEntity | Equality considers all fields | ✅ |
| Backend connection | REST API responds with proper status codes | ✅ `verify_backend.sh` (run after SQL applied) |
| Manual | Register a user → device row appears in Supabase | ⏳ |
| Manual | Restart app → device row rehydrates from Isar | ⏳ |
| Manual | Permission screen: deny photos → no crash, shows "Allow" | ⏳ |
| Manual | Permission screen: permanently deny contacts → "Open Settings" appears | ⏳ |
| Manual | Permission screen: skip notifications → chip shows "Skipped" | ⏳ |
| Manual | Battery optimization dialog appears on allow | ⏳ |
| Manual | After all permissions: Continue button enabled → dashboard | ⏳ |
| Manual | RLS: user A's device row invisible to user B | ⏳ |

## 12. Security Review

| Control | Implementation |
|---|---|
| Device row scoped to owner | RLS `devices_select_own` etc. enforce `auth.uid() = user_id` |
| Cannot register device without auth | `currentUserId()` returns '' if not authenticated → early `Left` return |
| Cannot set `is_active = false` for others' devices | RLS `devices_update_own` checks `auth.uid() = user_id` on both USING and WITH CHECK |
| Local device UUID in Isar | Plain on disk — no PII beyond model name + OS version. Acceptable. (Phase 12 may add Isar encryption.) |
| Permission state in `shared_preferences` | Only stores "skipped" flag + timestamps. No tokens, no PII. |
| No silent background location | Background location only requested after foreground, only when user taps "Allow" |
| Auto-start guidance only | No programmatic auto-start grant — only manufacturer-specific intent guidance (TBD Phase 4) |

## 13. Known Limitations (Phase 2)

1. **Isar generator must run** — `device_model.g.dart` is generated. Run `flutter pub run build_runner build --delete-conflicting-outputs` before `flutter run`.
2. **No lifecycle heartbeat yet** — `DeviceRepository.heartbeat()` exists but isn't called. Phase 3 wires `WidgetsBindingObserver` to call it on `AppLifecycleState.resumed`.
3. **No manufacturer-specific auto-start intent** — Phase 4 will add a guidance screen with intents for Xiaomi / Oppo / Vivo / Samsung.
4. **No FCM token upload** — `devices.fcm_token` column exists but is null. Phase 10 wires Firebase Cloud Messaging.
5. **Device name not editable after registration** — Phase 3 dashboard will add a "rename device" usecase.
6. **Call-log permission via Permission.phone** — `permission_handler` exposes call-log access via `Permission.phone`. This works but is not 100% reliable on all OEMs; Phase 8 (Call history module) will add a content-resolver probe to verify READ_CALL_LOG is actually granted.
