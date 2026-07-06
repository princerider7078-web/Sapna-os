import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { LocationPoint } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function LocationsPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Locations" active="/locations"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('locations').select('*').order('captured_at', { ascending: false }).limit(200);
  const rows = (data ?? []) as LocationPoint[];
  const columns: Column<LocationPoint>[] = [
    { key: 'captured_at', header: 'When', render: (r) => new Date(r.captured_at).toLocaleString() },
    { key: 'latitude', header: 'Latitude' },
    { key: 'longitude', header: 'Longitude' },
    { key: 'accuracy_m', header: 'Accuracy', render: (r) => r.accuracy_m != null ? `±${r.accuracy_m.toFixed(0)}m` : '—' },
    { key: 'source', header: 'Source' },
  ];
  return (
    <PageShell title="Locations" active="/locations">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
