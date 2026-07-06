import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { Photo } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function PhotosPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) {
    return (
      <PageShell title="Photos" active="/photos">
        <div className="card text-amber-700">Service role key not configured.</div>
      </PageShell>
    );
  }
  const { data } = await supabase
    .from('photos')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(100);

  const photos = (data ?? []) as Photo[];

  const columns: Column<Photo>[] = [
    { key: 'file_name', header: 'Filename' },
    { key: 'size_bytes', header: 'Size', render: (r) => `${(r.size_bytes / 1024).toFixed(1)} KB` },
    { key: 'mime_type', header: 'Type' },
    { key: 'captured_at', header: 'Captured', render: (r) => r.captured_at ? new Date(r.captured_at).toLocaleString() : '—' },
    { key: 'synced_at', header: 'Synced', render: (r) => r.synced_at ? new Date(r.synced_at).toLocaleString() : '—' },
    { key: 'is_deleted', header: 'Deleted', render: (r) => r.is_deleted ? '🗑️' : '✓' },
  ];

  return (
    <PageShell title="Photos" active="/photos">
      <div className="card">
        <DataTable columns={columns} rows={photos} />
      </div>
    </PageShell>
  );
}
