import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { Device } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function DevicesPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Devices" active="/devices"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('devices').select('*').order('created_at', { ascending: false }).limit(200);
  const rows = (data ?? []) as Device[];
  const columns: Column<Device>[] = [
    { key: 'device_name', header: 'Name' },
    { key: 'device_model', header: 'Model' },
    { key: 'os_version', header: 'OS' },
    { key: 'is_active', header: 'Active', render: (r) => r.is_active ? <span className="pill-green">active</span> : <span className="pill-slate">inactive</span> },
    { key: 'last_seen_at', header: 'Last seen', render: (r) => r.last_seen_at ? new Date(r.last_seen_at).toLocaleString() : '—' },
  ];
  return (
    <PageShell title="Devices" active="/devices">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
