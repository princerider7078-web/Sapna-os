import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { Video } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function VideosPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Videos" active="/videos"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('videos').select('*').order('created_at', { ascending: false }).limit(100);
  const rows = (data ?? []) as Video[];
  const columns: Column<Video>[] = [
    { key: 'file_name', header: 'Filename' },
    { key: 'size_bytes', header: 'Size', render: (r) => `${(r.size_bytes / (1024*1024)).toFixed(1)} MB` },
    { key: 'duration_sec', header: 'Duration', render: (r) => r.duration_sec ? `${Math.floor(r.duration_sec/60)}:${String(r.duration_sec%60).padStart(2,'0')}` : '—' },
    { key: 'captured_at', header: 'Captured', render: (r) => r.captured_at ? new Date(r.captured_at).toLocaleString() : '—' },
    { key: 'synced_at', header: 'Synced', render: (r) => r.synced_at ? new Date(r.synced_at).toLocaleString() : '—' },
  ];
  return (
    <PageShell title="Videos" active="/videos">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
