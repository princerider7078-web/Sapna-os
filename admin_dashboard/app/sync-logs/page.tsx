import { PageShell } from '@/components/Shell';
import { DataTable, Pill, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { SyncLog } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function SyncLogsPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Sync Logs" active="/sync-logs"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('sync_logs').select('*').order('created_at', { ascending: false }).limit(200);
  const rows = (data ?? []) as SyncLog[];
  const columns: Column<SyncLog>[] = [
    { key: 'created_at', header: 'When', render: (r) => new Date(r.created_at).toLocaleString() },
    { key: 'activity', header: 'Activity' },
    { key: 'resource_type', header: 'Resource' },
    { key: 'status', header: 'Status', render: (r) => <Pill status={r.status} /> },
  ];
  return (
    <PageShell title="Sync Logs" active="/sync-logs">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
