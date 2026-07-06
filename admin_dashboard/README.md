# Guardian Vault — Admin Dashboard

Next.js + TypeScript + Tailwind admin dashboard for Guardian Vault.

## Setup

```bash
cd admin_dashboard
cp .env.example .env.local
# Fill in:
#   NEXT_PUBLIC_SUPABASE_URL
#   NEXT_PUBLIC_SUPABASE_ANON_KEY
#   SUPABASE_SERVICE_ROLE_KEY   ← required for admin reads (server-only)

npm install
npm run dev
```

Open http://localhost:3000

## Architecture

- **Auth**: Supabase Auth (cookie-based SSR sessions via `@supabase/ssr`)
- **Middleware**: `middleware.ts` checks every request — redirects to `/login` if no session, returns `403` if user is not an admin
- **Admin gate**: `requireAdmin()` server helper verifies `profiles.is_admin = true` on every page
- **Service role key**: `createServiceSupabase()` bypasses RLS for admin reads. **NEVER** exposed to the browser — only used in server components.
- **UI**: Tailwind with brand color matching the Flutter app (Deep Indigo #3F51B5)

## Pages

| Route | Purpose |
|---|---|
| `/` | Dashboard overview (user/device/photo/etc counts) |
| `/login` | Admin sign-in |
| `/photos` | Photo metadata table |
| `/videos` | Video metadata table |
| `/contacts` | Contacts table |
| `/call-logs` | Call log table |
| `/locations` | Location points table |
| `/devices` | Registered devices |
| `/sync-logs` | Sync activity log |
| `/settings` | Per-user settings table |
| `/auth/signout` | POST — clears session |

## Promoting an admin

The `profiles.is_admin` column is `UPDATE`-revoked for `anon` and `authenticated` roles. To grant admin access to a user, run this SQL in Supabase Studio:

```sql
update public.profiles
set is_admin = true
where email = 'admin@example.com';
```

(You must be the project owner / use the service role to run this.)

## Security

- ✅ Middleware enforces auth on every page (except `/login`)
- ✅ Server-side admin check on every page (`requireAdmin()`)
- ✅ Service role key never sent to browser
- ✅ All admin reads go through service role client (bypasses RLS — by design, since admin needs cross-user visibility)
- ⚠️ Admin dashboard should be hosted on a private domain / behind VPN in production
