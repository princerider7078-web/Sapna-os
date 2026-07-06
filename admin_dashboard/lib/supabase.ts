/**
 * Supabase clients — browser + server (SSR cookie-based session).
 *
 * PRD §11 (Admin): access restricted via profiles.is_admin flag.
 * Server-side checks use the service role key (set in SUPABASE_SERVICE_ROLE_KEY)
 * to bypass RLS for admin reads. NEVER expose service role to the browser.
 */
import { createBrowserClient } from '@supabase/ssr';
import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';
import { createClient as createServiceClient, SupabaseClient } from '@supabase/supabase-js';

const URL = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const ANON = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
const SERVICE = process.env.SUPABASE_SERVICE_ROLE_KEY; // optional

/** Browser client (uses anon key + RLS). */
export function createBrowserSupabase() {
  return createBrowserClient(URL, ANON);
}

/** Server client bound to the incoming request's cookies (SSR auth). */
export function createServerSupabase() {
  const cookieStore = cookies();
  return createServerClient(URL, ANON, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, options)
          );
        } catch {
          // Called from a Server Component — safe to ignore.
        }
      },
    },
  });
}

/**
 * Service-role client — bypasses RLS. Use ONLY in server code that has
 * already verified the caller is an admin (see requireAdmin()).
 */
export function createServiceSupabase(): SupabaseClient | null {
  if (!SERVICE) return null;
  return createServiceClient(URL, SERVICE, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/**
 * Verify the current session's user is an admin. Returns the user id on
 * success; throws a redirect to /login otherwise.
 */
export async function requireAdmin() {
  const supabase = createServerSupabase();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) {
    throw new Error('UNAUTHENTICATED');
  }
  const { data: profile, error } = await supabase
    .from('profiles')
    .select('is_admin')
    .eq('id', user.id)
    .single();
  if (error || !profile?.is_admin) {
    throw new Error('FORBIDDEN');
  }
  return user.id;
}
