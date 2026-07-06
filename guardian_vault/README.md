# Guardian Vault

Personal Android **Backup & Recovery Platform** — offline-first, secure, production-ready.

Built per the attached PRD. **Flutter + Supabase + Isar + Riverpod + GoRouter + Material 3.**

## Project Status

Phase | Module | Status
---|---|---
1 | Project setup + Supabase + Authentication | ✅ Complete (awaiting approval)
2 | Permission manager + Device registration | ⏳ Pending
3 | Dashboard | ⏳ Pending
4 | Background sync engine | ⏳ Pending
5 | Photos module | ⏳ Pending
6 | Videos module | ⏳ Pending
7 | Contacts module | ⏳ Pending
8 | Call history module | ⏳ Pending
9 | Location module | ⏳ Pending
10 | Settings + Sync logs + Notifications | ⏳ Pending
11 | Admin dashboard (Next.js) | ⏳ Pending
12 | Testing + Performance + Security review | ⏳ Pending

## Getting Started

### 1. Flutter

```bash
cd guardian_vault
cp .env.example .env        # fill in Supabase URL + anon key
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### 2. Supabase

Apply migrations in order:

```bash
# Option A — Supabase CLI (recommended)
supabase db push

# Option B — paste files manually in Supabase Studio SQL editor
#   1. supabase/migrations/0001_init_auth.sql
#   2. supabase/policies/0001_rls_auth.sql
#   3. supabase/storage/0001_storage_buckets.sql
```

### 3. Android

- Min SDK: **26 (Android 8.0)**
- Package: `com.guardian.vault`
- Permissions declared in `AndroidManifest.xml` (requested per-phase)

## Architecture

Clean Architecture + Feature-First. Each feature folder contains `data/`, `domain/`, `presentation/`, `providers/`.

See `docs/phase1_auth_module.md` for the full Phase 1 module spec.

## Tech Stack

| Layer | Tech |
|---|---|
| UI | Flutter, Material 3 |
| State | Riverpod 2.x |
| Routing | GoRouter |
| Local DB | Isar |
| Backend | Supabase (Auth + Postgres + Storage) |
| Admin | Next.js + TypeScript + Tailwind (Phase 11) |

## Security

- JWT auth via Supabase, tokens persisted in `flutter_secure_storage`
- Strict RLS on every table (default-deny, `auth.uid() = user_id`)
- Storage buckets private, path-scoped policies
- No secrets in source — all keys via `.env`

## License

Proprietary. All rights reserved.
