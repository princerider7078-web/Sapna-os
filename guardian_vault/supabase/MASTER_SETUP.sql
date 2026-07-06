-- =============================================================
-- Guardian Vault — Master Backend Setup
-- Project: tixldwqimezqgrauqlfo
-- =============================================================
-- HOW TO APPLY:
--   1. Open Supabase Studio → SQL Editor → New query
--   2. Paste this ENTIRE file
--   3. Click Run (Ctrl/Cmd + Enter)
--   4. Expected: "Success. No rows returned."
--   5. Verify: Tables / Storage / Policies panels should show
--      profiles, devices, auth_sessions + 5 buckets + ~12 policies.
--
-- This file is IDEMPOTENT — safe to re-run.
-- =============================================================

-- ---------- extensions ----------
create extension if not exists "pgcrypto";
create extension if not exists "uuid-ossp";

-- ---------- helper: updated_at trigger fn ----------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------- helper: auto-create profile on user signup ----------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- ---------- helper: extract uid from storage path 'users/<uid>/...' ----------
create or replace function public.storage_owner_uid(path text)
returns uuid language sql stable as $$
  select split_part(path, '/', 2)::uuid
$$;

-- =============================================================
-- 1. profiles
-- =============================================================
create table if not exists public.profiles (
  id           uuid primary key references auth.users(id) on delete cascade,
  email        text not null,
  display_name text,
  is_admin     boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =============================================================
-- 2. devices (schema only — populated by Phase 2 app code)
-- =============================================================
create table if not exists public.devices (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles(id) on delete cascade,
  device_name   text not null,
  device_model  text,
  os_version    text,
  fcm_token     text,
  is_active     boolean not null default true,
  last_seen_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index if not exists devices_user_id_idx on public.devices(user_id);
create index if not exists devices_active_idx on public.devices(user_id, is_active);
drop trigger if exists devices_set_updated_at on public.devices;
create trigger devices_set_updated_at
  before update on public.devices
  for each row execute function public.set_updated_at();

-- =============================================================
-- 3. auth_sessions
-- =============================================================
create table if not exists public.auth_sessions (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  device_id   uuid references public.devices(id) on delete set null,
  issued_at   timestamptz not null default now(),
  expires_at  timestamptz,
  ip_address  inet,
  user_agent  text,
  revoked_at  timestamptz
);
create index if not exists auth_sessions_user_id_idx on public.auth_sessions(user_id);
create index if not exists auth_sessions_active_idx
  on public.auth_sessions(user_id, revoked_at);

-- =============================================================
-- 4. RLS — strict default-deny
-- =============================================================
alter table public.profiles      enable row level security;
alter table public.devices       enable row level security;
alter table public.auth_sessions enable row level security;

-- profiles
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles
  for insert with check (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

revoke update (is_admin) on public.profiles from anon, authenticated;

-- devices
drop policy if exists "devices_select_own" on public.devices;
create policy "devices_select_own" on public.devices
  for select using (auth.uid() = user_id);

drop policy if exists "devices_insert_own" on public.devices;
create policy "devices_insert_own" on public.devices
  for insert with check (auth.uid() = user_id);

drop policy if exists "devices_update_own" on public.devices;
create policy "devices_update_own" on public.devices
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "devices_delete_own" on public.devices;
create policy "devices_delete_own" on public.devices
  for delete using (auth.uid() = user_id);

-- auth_sessions
drop policy if exists "auth_sessions_select_own" on public.auth_sessions;
create policy "auth_sessions_select_own" on public.auth_sessions
  for select using (auth.uid() = user_id);

drop policy if exists "auth_sessions_insert_own" on public.auth_sessions;
create policy "auth_sessions_insert_own" on public.auth_sessions
  for insert with check (auth.uid() = user_id);

drop policy if exists "auth_sessions_revoke_own" on public.auth_sessions;
create policy "auth_sessions_revoke_own" on public.auth_sessions
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- =============================================================
-- 5. Storage buckets (private, MIME + size restricted)
-- =============================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('profile', 'profile', false,  5242880,
    array['image/jpeg', 'image/png', 'image/webp']),
  ('photos',  'photos',  false,  104857600,
    array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif']),
  ('videos',  'videos',  false,  1073741824,
    array['video/mp4', 'video/quicktime', 'video/3gpp']),
  ('exports', 'exports', false,  1073741824,
    array['application/zip', 'application/json', 'application/octet-stream']),
  ('temp',    'temp',    false,  104857600,
    array['application/octet-stream', 'image/*', 'video/*'])
on conflict (id) do nothing;

-- storage policies (path-scoped: users/<uid>/...)
drop policy if exists "storage_owner_select" on storage.objects;
create policy "storage_owner_select" on storage.objects
  for select using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

drop policy if exists "storage_owner_insert" on storage.objects;
create policy "storage_owner_insert" on storage.objects
  for insert with check (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

drop policy if exists "storage_owner_update" on storage.objects;
create policy "storage_owner_update" on storage.objects
  for update using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  )
  with check (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

drop policy if exists "storage_owner_delete" on storage.objects;
create policy "storage_owner_delete" on storage.objects
  for delete using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

-- =============================================================
-- 6. Comments / data dictionary
-- =============================================================
comment on table public.profiles      is '1:1 with auth.users. Holds display_name + is_admin flag.';
comment on table public.devices       is 'Devices registered per user. Phase 2 populates this.';
comment on table public.auth_sessions is 'Active + historical sessions per device. Used for revocation + audit.';
comment on column public.profiles.is_admin is 'Grants admin dashboard access. Set manually via SQL or admin tool.';

-- =============================================================
-- DONE. Verify with:
--   select count(*) from public.profiles;       -- 0 rows initially
--   select count(*) from storage.buckets where id in ('profile','photos','videos','exports','temp');  -- 5
--   select tablename, policyname from pg_policies where schemaname in ('public','storage') order by 1,2;
-- =============================================================
