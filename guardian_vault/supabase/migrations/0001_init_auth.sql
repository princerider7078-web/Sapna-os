-- Guardian Vault — Migration 0001: Auth schema
-- Phase 1: profiles, devices, auth_sessions + helper functions
--
-- Applies on top of the default Supabase auth schema (auth.users).

-- =========================================================
-- 0. Extensions
-- =========================================================
create extension if not exists "pgcrypto";      -- gen_random_uuid()
create extension if not exists "uuid-ossp";

-- =========================================================
-- 1. Helper functions
-- =========================================================

-- Sets updated_at = now() on every row update.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- =========================================================
-- 2. profiles table
--    1:1 with auth.users. Holds display_name + is_admin.
-- =========================================================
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

-- Auto-create a profiles row when a new auth.users record is inserted.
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

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =========================================================
-- 3. devices table (schema only — populated in Phase 2)
-- =========================================================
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

-- =========================================================
-- 4. auth_sessions table
--    Tracks active sessions per device for revocation + audit.
-- =========================================================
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

drop trigger if exists auth_sessions_set_updated_at on public.auth_sessions;
-- auth_sessions has no updated_at column (audit-only); skip the trigger.

-- =========================================================
-- 5. Comments for the data dictionary
-- =========================================================
comment on table public.profiles      is '1:1 with auth.users. Holds display_name + is_admin flag.';
comment on table public.devices       is 'Devices registered per user. Phase 2 populates this.';
comment on table public.auth_sessions is 'Active + historical sessions per device. Used for revocation + audit.';
comment on column public.profiles.is_admin is 'Grants admin dashboard access. Set manually via SQL or admin tool.';
