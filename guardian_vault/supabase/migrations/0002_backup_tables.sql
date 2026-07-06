-- Guardian Vault — Migration 0002: Backup data tables + sync_logs
-- Phase 4-9: photos, videos, contacts, call_logs, locations, sync_logs
--
-- Apply in Supabase Studio SQL Editor (idempotent).

-- =============================================================
-- 1. photos (Phase 5)
-- =============================================================
create table if not exists public.photos (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles(id) on delete cascade,
  device_id     uuid references public.devices(id) on delete set null,
  file_name     text not null,
  size_bytes    bigint not null,
  hash          text not null,
  mime_type     text not null,
  captured_at   timestamptz,
  storage_path  text not null,
  is_deleted    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  synced_at     timestamptz
);
create index if not exists photos_user_id_idx on public.photos(user_id);
create unique index if not exists photos_user_hash_idx on public.photos(user_id, hash);
drop trigger if exists photos_set_updated_at on public.photos;
create trigger photos_set_updated_at before update on public.photos
  for each row execute function public.set_updated_at();

-- =============================================================
-- 2. videos (Phase 6)
-- =============================================================
create table if not exists public.videos (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles(id) on delete cascade,
  device_id     uuid references public.devices(id) on delete set null,
  file_name     text not null,
  size_bytes    bigint not null,
  hash          text not null,
  mime_type     text not null,
  duration_sec  integer,
  captured_at   timestamptz,
  storage_path  text not null,
  is_deleted    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  synced_at     timestamptz not null default now()
);
create index if not exists videos_user_id_idx on public.videos(user_id);
create unique index if not exists videos_user_hash_idx on public.videos(user_id, hash);
drop trigger if exists videos_set_updated_at on public.videos;
create trigger videos_set_updated_at before update on public.videos
  for each row execute function public.set_updated_at();

-- =============================================================
-- 3. contacts (Phase 7) — versioned snapshots
-- =============================================================
create table if not exists public.contacts (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references public.profiles(id) on delete cascade,
  device_id      uuid references public.devices(id) on delete set null,
  display_name   text not null,
  phone_numbers  jsonb not null default '[]'::jsonb,
  emails         jsonb not null default '[]'::jsonb,
  hash           text not null,
  is_deleted     boolean not null default false,
  version        integer not null default 1,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  synced_at      timestamptz
);
create index if not exists contacts_user_id_idx on public.contacts(user_id);
create unique index if not exists contacts_user_hash_idx on public.contacts(user_id, hash);
drop trigger if exists contacts_set_updated_at on public.contacts;
create trigger contacts_set_updated_at before update on public.contacts
  for each row execute function public.set_updated_at();

-- =============================================================
-- 4. call_logs (Phase 8)
-- =============================================================
create table if not exists public.call_logs (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles(id) on delete cascade,
  device_id    uuid references public.devices(id) on delete set null,
  call_type    text not null check (call_type in ('incoming','outgoing','missed','rejected','blocked')),
  phone_number text not null,
  contact_name text,
  duration_sec integer not null default 0,
  occurred_at  timestamptz not null,
  hash         text not null,
  created_at   timestamptz not null default now(),
  synced_at    timestamptz
);
create index if not exists call_logs_user_id_idx on public.call_logs(user_id);
create unique index if not exists call_logs_user_hash_idx on public.call_logs(user_id, hash);

-- =============================================================
-- 5. locations (Phase 9)
-- =============================================================
create table if not exists public.locations (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles(id) on delete cascade,
  device_id    uuid references public.devices(id) on delete set null,
  latitude     double precision not null,
  longitude    double precision not null,
  accuracy_m   double precision,
  altitude_m   double precision,
  speed_mps    double precision,
  heading_deg  double precision,
  captured_at  timestamptz not null,
  source       text not null default 'foreground' check (source in ('foreground','background','manual')),
  hash         text not null,
  created_at   timestamptz not null default now(),
  synced_at    timestamptz
);
create index if not exists locations_user_id_idx on public.locations(user_id);
create index if not exists locations_user_captured_idx on public.locations(user_id, captured_at desc);
create unique index if not exists locations_user_hash_idx on public.locations(user_id, hash);

-- =============================================================
-- 6. sync_logs (Phase 4 + 10)
-- =============================================================
create table if not exists public.sync_logs (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles(id) on delete cascade,
  device_id    uuid references public.devices(id) on delete set null,
  activity     text not null,        -- 'queue_run' | 'upload' | 'verify' | 'heartbeat' | etc.
  resource_type text,                -- 'photo' | 'video' | 'contact' | 'call_log' | 'location'
  status       text not null,        -- 'success' | 'failed' | 'skipped'
  details      jsonb,
  created_at   timestamptz not null default now()
);
create index if not exists sync_logs_user_id_idx on public.sync_logs(user_id);
create index if not exists sync_logs_user_created_idx on public.sync_logs(user_id, created_at desc);

-- =============================================================
-- 7. settings (Phase 10)
-- =============================================================
create table if not exists public.settings (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null unique references public.profiles(id) on delete cascade,
  auto_backup          boolean not null default true,
  wifi_only            boolean not null default true,
  mobile_data_allowed  boolean not null default false,
  theme_mode           text not null default 'system' check (theme_mode in ('light','dark','system')),
  sync_frequency_sec   integer not null default 3600,
  notifications_enabled boolean not null default true,
  updated_at   timestamptz not null default now()
);
drop trigger if exists settings_set_updated_at on public.settings;
create trigger settings_set_updated_at before update on public.settings
  for each row execute function public.set_updated_at();

-- =============================================================
-- 8. RLS — strict default-deny on all new tables
-- =============================================================
alter table public.photos     enable row level security;
alter table public.videos     enable row level security;
alter table public.contacts   enable row level security;
alter table public.call_logs  enable row level security;
alter table public.locations  enable row level security;
alter table public.sync_logs  enable row level security;
alter table public.settings   enable row level security;

-- Generic policy generator (manual per table for clarity)
create policy "photos_select_own"     on public.photos     for select using (auth.uid() = user_id);
create policy "photos_insert_own"     on public.photos     for insert with check (auth.uid() = user_id);
create policy "photos_update_own"     on public.photos     for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "photos_delete_own"     on public.photos     for delete using (auth.uid() = user_id);

create policy "videos_select_own"     on public.videos     for select using (auth.uid() = user_id);
create policy "videos_insert_own"     on public.videos     for insert with check (auth.uid() = user_id);
create policy "videos_update_own"     on public.videos     for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "videos_delete_own"     on public.videos     for delete using (auth.uid() = user_id);

create policy "contacts_select_own"   on public.contacts   for select using (auth.uid() = user_id);
create policy "contacts_insert_own"   on public.contacts   for insert with check (auth.uid() = user_id);
create policy "contacts_update_own"   on public.contacts   for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "contacts_delete_own"   on public.contacts   for delete using (auth.uid() = user_id);

create policy "call_logs_select_own"  on public.call_logs  for select using (auth.uid() = user_id);
create policy "call_logs_insert_own"  on public.call_logs  for insert with check (auth.uid() = user_id);
create policy "call_logs_update_own"  on public.call_logs  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "call_logs_delete_own"  on public.call_logs  for delete using (auth.uid() = user_id);

create policy "locations_select_own"  on public.locations  for select using (auth.uid() = user_id);
create policy "locations_insert_own"  on public.locations  for insert with check (auth.uid() = user_id);
create policy "locations_update_own"  on public.locations  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "locations_delete_own"  on public.locations  for delete using (auth.uid() = user_id);

create policy "sync_logs_select_own"  on public.sync_logs  for select using (auth.uid() = user_id);
create policy "sync_logs_insert_own"  on public.sync_logs  for insert with check (auth.uid() = user_id);
create policy "sync_logs_update_own"  on public.sync_logs  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "settings_select_own"   on public.settings   for select using (auth.uid() = user_id);
create policy "settings_insert_own"   on public.settings   for insert with check (auth.uid() = user_id);
create policy "settings_update_own"   on public.settings   for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- =============================================================
-- DONE. Verify with:
--   select tablename from pg_tables where schemaname = 'public' order by 1;
--   select count(*) from pg_policies where schemaname = 'public';
-- =============================================================
