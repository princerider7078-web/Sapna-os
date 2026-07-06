-- Guardian Vault — Migration 0001 (policies): RLS for auth-related tables
--
-- Strict default-deny. Every policy enforces auth.uid() = user_id.
-- Admin overrides (read-only) added later when admin dashboard lands (Phase 11).

-- =========================================================
-- 0. Force RLS everywhere
-- =========================================================
alter table public.profiles      enable row level security;
alter table public.devices       enable row level security;
alter table public.auth_sessions enable row level security;

-- =========================================================
-- 1. profiles
--    Owner can SELECT / INSERT (self) / UPDATE (self).
--    No DELETE from app — profiles rows are cascade-deleted when
--    auth.users rows are deleted (i.e. user deletes their account
--    via Supabase dashboard / admin only).
-- =========================================================
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Critical: user may NOT toggle is_admin themselves.
-- Enforced via column-level GRANT below.
revoke update (is_admin) on public.profiles from anon, authenticated;
-- Only service_role (server-side) can set is_admin.

-- =========================================================
-- 2. devices
--    Owner can SELECT / INSERT / UPDATE / DELETE their own devices.
-- =========================================================
drop policy if exists "devices_select_own" on public.devices;
create policy "devices_select_own"
  on public.devices for select
  using (auth.uid() = user_id);

drop policy if exists "devices_insert_own" on public.devices;
create policy "devices_insert_own"
  on public.devices for insert
  with check (auth.uid() = user_id);

drop policy if exists "devices_update_own" on public.devices;
create policy "devices_update_own"
  on public.devices for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "devices_delete_own" on public.devices;
create policy "devices_delete_own"
  on public.devices for delete
  using (auth.uid() = user_id);

-- =========================================================
-- 3. auth_sessions
--    Owner can SELECT + INSERT (log their own session).
--    UPDATE only for revoking (setting revoked_at).
--    DELETE disabled — audit log must be immutable.
-- =========================================================
drop policy if exists "auth_sessions_select_own" on public.auth_sessions;
create policy "auth_sessions_select_own"
  on public.auth_sessions for select
  using (auth.uid() = user_id);

drop policy if exists "auth_sessions_insert_own" on public.auth_sessions;
create policy "auth_sessions_insert_own"
  on public.auth_sessions for insert
  with check (auth.uid() = user_id);

drop policy if exists "auth_sessions_revoke_own" on public.auth_sessions;
create policy "auth_sessions_revoke_own"
  on public.auth_sessions for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- =========================================================
-- 4. Future: admin role
--    Phase 11 will add admin policies that bypass user_id check
--    when profiles.is_admin = true. Not enabled in Phase 1.
-- =========================================================
