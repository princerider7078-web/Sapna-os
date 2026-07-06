import { PageShell } from '@/components/Shell';
import { DataTable, type Column } from '@/components/DataTable';
import { requireAdmin, createServiceSupabase } from '@/lib/supabase';
import type { Contact } from '@/types/database';

export const dynamic = 'force-dynamic';

export default async function ContactsPage() {
  await requireAdmin();
  const supabase = createServiceSupabase();
  if (!supabase) return <PageShell title="Contacts" active="/contacts"><div className="card">Service role key not configured.</div></PageShell>;
  const { data } = await supabase.from('contacts').select('*').order('display_name').limit(200);
  const rows = (data ?? []) as Contact[];
  const columns: Column<Contact>[] = [
    { key: 'display_name', header: 'Name' },
    { key: 'phone_numbers', header: 'Phones', render: (r) => r.phone_numbers.join(', ') || '—' },
    { key: 'emails', header: 'Emails', render: (r) => r.emails.join(', ') || '—' },
    { key: 'version', header: 'Version' },
    { key: 'synced_at', header: 'Synced', render: (r) => r.synced_at ? new Date(r.synced_at).toLocaleString() : '—' },
  ];
  return (
    <PageShell title="Contacts" active="/contacts">
      <div className="card"><DataTable columns={columns} rows={rows} /></div>
    </PageShell>
  );
}
