# Guardian Vault

> Personal Android **Backup & Recovery Platform** — offline-first, secure, production-ready.
> Built per the attached PRD. **Flutter + Supabase + Isar + Riverpod + GoRouter + Material 3.**

## Repository Structure

```
.
├── guardian_vault/      # Flutter Android app (main client)
├── admin_dashboard/     # Next.js admin dashboard
└── docs/                # Phase documentation + security review
```

## Tech Stack

| Layer | Tech |
|---|---|
| Mobile | Flutter (latest stable), Material 3 |
| State | Riverpod 2.x |
| Routing | GoRouter |
| Local DB | Isar (offline-first) |
| Backend | Supabase (Auth + Postgres + Storage) |
| Admin | Next.js 14 + TypeScript + Tailwind |

## Phases Delivered

| Phase | Module | Status |
|---|---|---|
| 1 | Project setup + Supabase + Authentication | ✅ |
| 2 | Permission manager + Device registration | ✅ |
| 3 | Dashboard | ✅ |
| 4 | Background sync engine | ✅ |
| 5 | Photos module | ✅ |
| 6 | Videos module | ✅ |
| 7 | Contacts module | ✅ |
| 8 | Call history module | ✅ |
| 9 | Location module | ✅ |
| 10 | Settings + Sync logs + Notifications | ✅ |
| 11 | Admin dashboard | ✅ |
| 12 | Testing + Security review | ✅ |

## Quick Start

### 1. Backend (Supabase)

Apply SQL migrations in Supabase Studio → SQL Editor:

1. `guardian_vault/supabase/MASTER_SETUP.sql` — creates profiles, devices, auth_sessions + RLS + 5 storage buckets
2. `guardian_vault/supabase/migrations/0002_backup_tables.sql` — creates photos, videos, contacts, call_logs, locations, sync_logs, settings + RLS

Verify:
```bash
cd guardian_vault && bash scripts/verify_backend.sh
```

### 2. Flutter App

```bash
cd guardian_vault
cp .env.example .env        # fill in Supabase URL + anon key
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter test                # 50+ unit tests
flutter run
```

### 3. Admin Dashboard

```bash
cd admin_dashboard
cp .env.example .env.local
# Fill in NEXT_PUBLIC_SUPABASE_URL + NEXT_PUBLIC_SUPABASE_ANON_KEY + SUPABASE_SERVICE_ROLE_KEY
npm install
npm run dev
```

Promote yourself to admin (in Supabase Studio SQL editor):
```sql
update public.profiles
set is_admin = true
where email = 'your@email.com';
```

## Architecture

Clean Architecture + Feature-First. Each Flutter feature folder contains `data/`, `domain/`, `presentation/`, `providers/`.

See `docs/phase1_auth_module.md`, `docs/phase2_permissions_devices.md`, `docs/phase12_security_review.md` for details.

## Security

- JWT auth via Supabase, tokens persisted in `flutter_secure_storage` (Android Keystore)
- Strict RLS on every table (default-deny, `auth.uid() = user_id`)
- `profiles.is_admin` column write-revoked from `anon`/`authenticated` roles
- Storage buckets private, path-scoped policies
- No secrets in source — all keys via `.env`

## License

Proprietary. All rights reserved.
