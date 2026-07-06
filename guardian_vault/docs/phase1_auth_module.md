# Phase 1 — Module Documentation: Project Setup + Supabase + Authentication

> Guardian Vault — Personal Android Backup & Recovery Platform.
> This document covers Phase 1 only. Each subsequent phase appends its own doc.

## 1. Module Overview

Phase 1 lays the foundation every later phase depends on:

- **Project skeleton** — Flutter project with strict Clean Architecture + feature-first folder structure, Material 3 theme, lint rules, environment loader.
- **Android config** — `com.guardian.vault`, minSdk 26, all permissions declared upfront (requested at runtime per-phase), Material 3 theme.
- **Core layer** — logger, error taxonomy (sealed `Failure` + `AppException`), network info, secure storage service, Isar provider stub, session manager, validators, theme, GoRouter with auth-aware redirects.
- **Auth feature** — full vertical slice: domain (`UserEntity`, `AuthRepository`, usecases) → data (`AuthRemoteDataSource`, `AuthRepositoryImpl`, `AuthSessionModel`) → presentation (Splash, Login, Register, Forgot Password) → providers (Riverpod).
- **Supabase** — `profiles`, `devices`, `auth_sessions` tables; strict RLS policies; 5 storage buckets (`profile`, `photos`, `videos`, `exports`, `temp`) with path-scoped policies.

Phase 1 is independently runnable: `flutter pub get && flutter run` boots into Splash → restores session (or shows Login) → routes to a placeholder Dashboard.

## 2. Folder Structure

```
guardian_vault/
├── android/                          # Android config (PRD §11)
│   ├── app/
│   │   ├── build.gradle              # minSdk 26, targetSdk 34, com.guardian.vault
│   │   └── src/main/
│   │       ├── AndroidManifest.xml   # all permissions declared, requested per-phase
│   │       ├── kotlin/com/guardian/vault/MainActivity.kt
│   │       └── res/values/styles.xml # Material 3 theme
│   ├── settings.gradle
│   ├── build.gradle
│   └── gradle.properties
├── lib/
│   ├── main.dart                     # entry point
│   ├── app/
│   │   ├── app.dart                  # MaterialApp.router
│   │   └── router.dart               # GoRouter + auth redirects
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   ├── supabase_config.dart  # reads .env, no hardcoded keys
│   │   │   └── storage_paths.dart
│   │   ├── errors/
│   │   │   ├── failures.dart         # sealed Failure hierarchy
│   │   │   └── exceptions.dart       # internal AppException hierarchy
│   │   ├── theme/
│   │   │   ├── app_colors.dart       # Deep Indigo seed
│   │   │   └── app_theme.dart        # Material 3 light/dark
│   │   ├── network/network_info.dart
│   │   ├── storage/
│   │   │   ├── secure_storage_service.dart  # Android Keystore
│   │   │   └── isar_provider.dart           # Isar instance provider
│   │   ├── session/session_manager.dart     # token persist/restore
│   │   ├── logger/app_logger.dart
│   │   └── utils/validators.dart
│   └── features/auth/
│       ├── data/
│       │   ├── datasources/auth_remote_data_source.dart
│       │   ├── models/auth_session_model.dart
│       │   └── repositories/auth_repository_impl.dart
│       ├── domain/
│       │   ├── entities/user_entity.dart
│       │   ├── repositories/auth_repository.dart
│       │   └── usecases/
│       │       ├── login_usecase.dart
│       │       ├── register_usecase.dart
│       │       ├── logout_usecase.dart
│       │       ├── forgot_password_usecase.dart
│       │       └── restore_session_usecase.dart
│       ├── presentation/
│       │   ├── screens/
│       │   │   ├── splash_screen.dart
│       │   │   ├── login_screen.dart
│       │   │   ├── register_screen.dart
│       │   │   └── forgot_password_screen.dart
│       │   └── widgets/
│       │       ├── auth_email_field.dart
│       │       └── auth_password_field.dart
│       └── providers/
│           ├── auth_providers.dart   # all Riverpod providers
│           └── auth_state.dart       # AuthState sealed class + notifier
├── test/features/auth/
│   ├── validators_test.dart
│   ├── auth_repository_test.dart
│   └── auth_state_test.dart
├── supabase/
│   ├── migrations/0001_init_auth.sql     # profiles, devices, auth_sessions
│   ├── policies/0001_rls_auth.sql        # strict default-deny RLS
│   └── storage/0001_storage_buckets.sql  # 5 private buckets + policies
├── docs/phase1_auth_module.md
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
├── .env.example
└── README.md
```

## 3. File List (Phase 1)

### Project root
- `pubspec.yaml`
- `analysis_options.yaml`
- `.gitignore`
- `.env.example`
- `README.md`

### Android (4)
- `android/build.gradle`
- `android/settings.gradle`
- `android/gradle.properties`
- `android/app/build.gradle`
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/guardian/vault/MainActivity.kt`
- `android/app/src/main/res/values/styles.xml`
- `android/app/src/main/res/xml/data_extraction_rules.xml`

### Core (12)
- `lib/main.dart`
- `lib/app/app.dart`
- `lib/app/router.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/constants/supabase_config.dart`
- `lib/core/constants/storage_paths.dart`
- `lib/core/errors/failures.dart`
- `lib/core/errors/exceptions.dart`
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/network/network_info.dart`
- `lib/core/storage/secure_storage_service.dart`
- `lib/core/storage/isar_provider.dart`
- `lib/core/session/session_manager.dart`
- `lib/core/logger/app_logger.dart`
- `lib/core/utils/validators.dart`

### Auth feature (16)
- `lib/features/auth/domain/entities/user_entity.dart`
- `lib/features/auth/domain/repositories/auth_repository.dart`
- `lib/features/auth/domain/usecases/login_usecase.dart`
- `lib/features/auth/domain/usecases/register_usecase.dart`
- `lib/features/auth/domain/usecases/logout_usecase.dart`
- `lib/features/auth/domain/usecases/forgot_password_usecase.dart`
- `lib/features/auth/domain/usecases/restore_session_usecase.dart`
- `lib/features/auth/data/datasources/auth_remote_data_source.dart`
- `lib/features/auth/data/models/auth_session_model.dart`
- `lib/features/auth/data/repositories/auth_repository_impl.dart`
- `lib/features/auth/presentation/screens/splash_screen.dart`
- `lib/features/auth/presentation/screens/login_screen.dart`
- `lib/features/auth/presentation/screens/register_screen.dart`
- `lib/features/auth/presentation/screens/forgot_password_screen.dart`
- `lib/features/auth/presentation/widgets/auth_email_field.dart`
- `lib/features/auth/presentation/widgets/auth_password_field.dart`
- `lib/features/auth/providers/auth_providers.dart`
- `lib/features/auth/providers/auth_state.dart`

### Supabase (3)
- `supabase/migrations/0001_init_auth.sql`
- `supabase/policies/0001_rls_auth.sql`
- `supabase/storage/0001_storage_buckets.sql`

### Tests (3)
- `test/features/auth/validators_test.dart`
- `test/features/auth/auth_repository_test.dart`
- `test/features/auth/auth_state_test.dart`

## 4. Responsibilities

| Layer | Responsibility |
|---|---|
| `core/constants` | Compile-time + env-driven configuration; no secrets in code |
| `core/errors` | Sealed `Failure` (UI-facing) + `AppException` (internal); no stringly-typed errors |
| `core/theme` | Material 3 light + dark from Deep Indigo seed; typography via Google Fonts |
| `core/network` | `NetworkInfo` exposes connectivity; repos short-circuit when offline |
| `core/storage` | `SecureStorageService` for JWT in Android Keystore; `isarProvider` for local DB |
| `core/session` | `SessionManager` persists / restores / clears JWT |
| `core/logger` | `AppLogger` wraps `logger` package; dev vs prod configs |
| `core/utils` | Validators (email, password, display_name) using `fpdart.Either` |
| `app/router` | GoRouter with `refreshListenable` bridged to `authStateProvider` |
| `features/auth/domain` | Pure Dart: `UserEntity`, `AuthRepository` contract, usecases |
| `features/auth/data` | Supabase data source + repository impl; exception→Failure mapping |
| `features/auth/presentation` | Material 3 screens; form validation, loading/error states |
| `features/auth/providers` | Riverpod providers + `AuthStateNotifier` (single source of auth truth) |

## 5. Data Flow — Login

```
User taps "Sign in"
      │
      ▼
LoginScreen._submit()
      │  validates form
      ▼
AuthStateNotifier.login(email, password)
      │
      ▼
LoginUsecase → AuthRepository.login
      │
      ├─ NetworkInfo.isConnected?  ── no ──▶ Left(NetworkFailure)
      │
      ▼  yes
AuthRemoteDataSource.login (Supabase auth.signInWithPassword)
      │
      ├─ AuthException ───────────────▶ mapped to typed Failure
      ├─ UnknownException ────────────▶ UnknownFailure
      │
      ▼  success
SessionManager.persist(session)
      │  writes JWT to Android Keystore
      ▼
AuthRemoteDataSource.fetchIsAdmin(uid)
      │  reads profiles.is_admin
      ▼
AuthRepository returns Right(UserEntity)
      │
      ▼
AuthStateNotifier state = AuthStateAuthenticated(user)
      │
      ▼
goRouterProvider.refreshListenable fires
      │
      ▼
GoRouter redirect: dashboard
```

## 6. API Flow

| User action | Supabase call | Local effect |
|---|---|---|
| Register | `auth.signUp(email, password, data: {display_name})` | `handle_new_user()` trigger creates `profiles` row; session persisted |
| Login | `auth.signInWithPassword(email, password)` | JWT persisted to secure storage |
| Forgot password | `auth.resetPasswordForEmail(email)` | None |
| Logout | `auth.signOut()` | Local session cleared |
| App start | `auth.recoverSession(stored refresh token)` | If invalid, session cleared → Login |

`profiles.is_admin` is fetched separately via a `select` on the `profiles` table (RLS-protected — user can read only their own row, and the `is_admin` column is UPDATE-revoked from `anon`/`authenticated`).

## 7. Local Database Flow

Phase 1 does not write to Isar (auth doesn't need it). Isar is opened with no schemas; Phase 2 adds `DeviceModel`, Phase 4 adds `UploadQueueItem`, etc. `secure_storage_service.dart` (Android Keystore) handles all auth persistence for Phase 1.

## 8. Sync Flow

Not applicable in Phase 1. Phase 4 (Background Sync Engine) wires Isar + Supabase together. The `SessionManager` does, however, restore the JWT from secure storage on app start so the sync engine can resume without re-auth.

## 9. Error Flow

```
Supabase AuthException
      │
      ▼
AuthRemoteDataSource throws AuthException(message)
      │
      ▼
AuthRepositoryImpl._mapAuthException
      │  pattern-matches on message
      ▼
Failure (InvalidCredentialsFailure | EmailAlreadyInUseFailure |
         WeakPasswordFailure | InvalidEmailFailure |
         EmailNotConfirmedFailure | UnknownFailure)
      │
      ▼
AuthStateNotifier state = AuthStateError(failure)
      │
      ▼
LoginScreen reads state, calls _showError(failure)
      │
      ▼
SnackBar(failure.message)
```

Network errors short-circuit before any Supabase call: `NetworkInfo.isConnected = false` → `Left(NetworkFailure)` directly. No exception is ever thrown to the UI.

## 10. Testing Checklist

| Area | Test | Status |
|---|---|---|
| Validators | Email rejects malformed, accepts valid, trims | ✅ `validators_test.dart` |
| Validators | Password enforces 8+ chars, 1 letter, 1 digit | ✅ |
| Validators | Display name 1–50 chars | ✅ |
| Auth repo | Returns `NetworkFailure` when offline (login/register/forgot) | ✅ `auth_repository_test.dart` |
| Auth repo | `logout()` clears local session even if remote throws | ✅ |
| Auth state | Sealed class equality / identity | ✅ `auth_state_test.dart` |
| Auth state | `UserEntity.copyWith` preserves unspecified fields | ✅ |
| Manual | Login screen renders, validates, submits, shows SnackBar on error | ⏳ Manual (requires Supabase env) |
| Manual | Register screen creates user, profile auto-created by trigger | ⏳ Manual |
| Manual | Forgot password screen shows success state | ⏳ Manual |
| Manual | App restart restores session, routes to dashboard | ⏳ Manual |
| Manual | Logout clears session, routes to login | ⏳ Manual |
| Manual | RLS: user A cannot read user B's profile row | ⏳ Manual (Supabase SQL editor) |

### Manual test procedure

1. Copy `.env.example` → `.env`, fill in Supabase URL + anon key.
2. Apply SQL: `0001_init_auth.sql`, `0001_rls_auth.sql`, `0001_storage_buckets.sql`.
3. `flutter pub get`
4. `flutter test` — all unit tests should pass.
5. `flutter run` — verify:
   - App boots to Splash → Login.
   - Register flow creates user + `profiles` row appears in Supabase.
   - Login → Dashboard placeholder.
   - Hot-restart app → session restored, goes straight to Dashboard.
   - Logout → Login screen.
6. RLS spot-check (in Supabase SQL editor, logged in as user A):
   ```sql
   select * from public.profiles where id = '<user B uuid>';
   -- must return 0 rows
   ```

## 11. Security Review

| Control | Implementation |
|---|---|
| No secrets in source | All keys via `.env` (`flutter_dotenv`) or `--dart-define` |
| JWT in secure storage | `flutter_secure_storage` with `AndroidOptions(encryptedSharedPreferences: true)` (Android Keystore) |
| Strict RLS | Every table `enable row level security`; policies use `auth.uid() = user_id` |
| `is_admin` column protected | `revoke update (is_admin) from anon, authenticated`; only `service_role` can set |
| Auth redirects | GoRouter redirect blocks access to `/dashboard` when unauthenticated; blocks access to `/login` when authenticated |
| Logout cleanup | `SessionManager.clearLocal()` always runs (in `finally`) even if remote signOut throws |
| No auto metadata leak | `handle_new_user()` trigger sets `display_name` only from `user_metadata` or email handle |
| Storage isolation | Path-scoped policies: `auth.uid() = storage_owner_uid(name)` where `name = 'users/<uid>/...'` |

## 12. Known Limitations (Phase 1)

1. **No Isar collections yet** — Isar is opened with empty schema array. Phase 2 adds the first collection.
2. **No FCM / push token upload** — `devices.fcm_token` column exists but is not populated. Phase 10 (Notifications) wires this.
3. **No admin role policies** — Phase 11 adds admin-dashboard RLS overrides.
4. **No background sync service** — declared in `AndroidManifest.xml` as commented-out; Phase 4 enables it.
5. **`AuthStateError` treated as unauthenticated by router** — user is sent back to login. Could be made more granular later (e.g. show error screen, keep route).
6. **No email verification enforcement** — Supabase project setting controls this; app gracefully handles either mode.
