-- Guardian Vault — Migration 0001 (storage): bucket declarations
--
-- Creates 5 private buckets now so per-phase policies can be added
-- without re-touching storage. Every bucket is private (public = false).
--
-- Path convention: users/{uid}/<resource>/<filename>
-- Enforced by storage policies below.

-- =========================================================
-- 1. Buckets
-- =========================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('profile', 'profile', false,  5242880,  -- 5 MB avatars
    array['image/jpeg', 'image/png', 'image/webp']),
  ('photos',  'photos',  false,  104857600, -- 100 MB
    array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif']),
  ('videos',  'videos',  false,  1073741824, -- 1 GB
    array['video/mp4', 'video/quicktime', 'video/3gpp']),
  ('exports', 'exports', false,  1073741824, -- 1 GB
    array['application/zip', 'application/json', 'application/octet-stream']),
  ('temp',    'temp',    false,  104857600,  -- 100 MB scratch
    array['application/octet-stream', 'image/*', 'video/*'])
on conflict (id) do nothing;

-- =========================================================
-- 2. Storage policies — Phase 1 baseline
--    Owner can CRUD objects under users/{uid}/... in any bucket.
--    Per-bucket MIME / size constraints live above (see allowed_mime_types).
--    Phase 5+ will tighten these per-bucket if needed.
-- =========================================================

-- Helper: extract uid from the path 'users/<uid>/...'
create or replace function public.storage_owner_uid(path text)
returns uuid
language sql
stable
as $$
  select split_part(path, '/', 2)::uuid
$$;

-- SELECT (read / download)
drop policy if exists "storage_owner_select" on storage.objects;
create policy "storage_owner_select"
  on storage.objects for select
  using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

-- INSERT (upload)
drop policy if exists "storage_owner_insert" on storage.objects;
create policy "storage_owner_insert"
  on storage.objects for insert
  with check (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

-- UPDATE (replace / move)
drop policy if exists "storage_owner_update" on storage.objects;
create policy "storage_owner_update"
  on storage.objects for update
  using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  )
  with check (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

-- DELETE
drop policy if exists "storage_owner_delete" on storage.objects;
create policy "storage_owner_delete"
  on storage.objects for delete
  using (
    bucket_id in ('profile', 'photos', 'videos', 'exports', 'temp')
    and auth.uid() = public.storage_owner_uid(name)
  );

-- =========================================================
-- 3. Notes
-- =========================================================
-- - Buckets are private; signed URLs required for any download.
-- - admin role (Phase 11) will add a service-role-based read policy.
-- - temp bucket: a separate pg_cron job (set up in Phase 4) will
--   purge objects older than 24 hours.
