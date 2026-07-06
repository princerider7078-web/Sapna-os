import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { CallLog } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function CallLogsPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Call Logs" active="/call-logs"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('call_logs').select('*').order('occurred_at', { ascending: false }).limit(200);
  const rows = (data ?? []) as CallLog[];
  const columns: Column<CallLog>[] = [
    { key: 'occurred_at', header: 'When', render: (r) => new Date(r.occurred_at).toLocaleString() },
    { key: 'call_type', header: 'Type' },
    { key: 'phone_number', header: 'Number' },
    { key: 'contact_name', header: 'Contact' },
    { key: 'duration_sec', header: 'Duration', render: (r) => `${r.duration_sec}s` },
  ];
  return (
    <PageShell title="Call Logs" active="/call-logs">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
