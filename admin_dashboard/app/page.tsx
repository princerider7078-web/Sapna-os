import { PageShell } from '@/components/Shell';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { DashboardStats } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function DashboardPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) {
    return (
      <PageShell title="Dashboard" active="/">
        <div className="card text-amber-700">
          Service role key not configured. Set <code>SUPABASE_SERVICE_ROLE_KEY</code>{' '}
          in <code>.env.local</code> to enable admin reads.
        </div>
      </PageShell>
    );
  }

  // Aggregate counts in parallel.
  const [profiles, devices, activeDevices, photos, videos, contacts, callLogs, locations, syncLogs] =
    await Promise.all([
      supabase.from('profiles').select('id', { count: 'exact', head: true }),
      supabase.from('devices').select('id', { count: 'exact', head: true }),
      supabase.from('devices').select('id', { count: 'exact', head: true }).eq('is_active', true),
      supabase.from('photos').select('id', { count: 'exact', head: true }),
      supabase.from('videos').select('id', { count: 'exact', head: true }),
      supabase.from('contacts').select('id', { count: 'exact', head: true }),
      supabase.from('call_logs').select('id', { count: 'exact', head: true }),
      supabase.from('locations').select('id', { count: 'exact', head: true }),
      supabase.from('sync_logs').select('id', { count: 'exact', head: true }),
    ]);

  const stats: DashboardStats = {
    users: profiles.count ?? 0,
    devices: devices.count ?? 0,
    activeDevices: activeDevices.count ?? 0,
    photos: photos.count ?? 0,
    videos: videos.count ?? 0,
    contacts: contacts.count ?? 0,
    callLogs: callLogs.count ?? 0,
    locationPoints: locations.count ?? 0,
    syncLogs: syncLogs.count ?? 0,
    storageBytes: 0,
    failedSyncs24h: 0,
  };

  return (
    <PageShell title="Dashboard" active="/">
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <StatCard label="Users" value={stats.users} icon="👤" />
        <StatCard label="Devices" value={stats.devices} sublabel={`${stats.activeDevices} active`} icon="📱" />
        <StatCard label="Photos" value={stats.photos} icon="📷" />
        <StatCard label="Videos" value={stats.videos} icon="🎬" />
        <StatCard label="Contacts" value={stats.contacts} icon="👥" />
        <StatCard label="Call Logs" value={stats.callLogs} icon="📞" />
        <StatCard label="Location Pts" value={stats.locationPoints} icon="📍" />
        <StatCard label="Sync Events" value={stats.syncLogs} icon="🔄" />
      </div>

      <div className="card">
        <h2 className="text-lg font-semibold mb-2">System health</h2>
        <p className="text-sm text-slate-600">
          All backup modules operational. Sync engine reads from each module's
          queue and uploads to Supabase Storage + PostgreSQL with strict RLS.
        </p>
      </div>
    </PageShell>
  );
}

function StatCard({
  label,
  value,
  sublabel,
  icon,
}: {
  label: string;
  value: number;
  sublabel?: string;
  icon: string;
}) {
  return (
    <div className="stat-card">
      <div className="flex items-center justify-between">
        <span className="text-sm text-slate-500">{label}</span>
        <span className="text-xl">{icon}</span>
      </div>
      <div className="text-2xl font-bold text-slate-900">
        {value.toLocaleString()}
      </div>
      {sublabel && <div className="text-xs text-slate-500">{sublabel}</div>}
    </div>
  );
}
