import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { Settings } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function SettingsPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Settings" active="/settings"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('settings').select('*').limit(200);
  const rows = (data ?? []) as Settings[];
  const columns: Column<Settings>[] = [
    { key: 'user_id', header: 'User' },
    { key: 'auto_backup', header: 'Auto Backup', render: (r) => r.auto_backup ? '✓' : '✗' },
    { key: 'wifi_only', header: 'WiFi Only', render: (r) => r.wifi_only ? '✓' : '✗' },
    { key: 'theme_mode', header: 'Theme' },
    { key: 'sync_frequency_sec', header: 'Sync Freq', render: (r) => `${r.sync_frequency_sec}s` },
    { key: 'notifications_enabled', header: 'Notifications', render: (r) => r.notifications_enabled ? '✓' : '✗' },
  ];
  return (
    <PageShell title="Settings" active="/settings">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
