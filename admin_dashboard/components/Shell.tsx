import Link from 'next/link';

const NAV = [
  { href: '/', label: 'Dashboard', icon: '📊' },
  { href: '/photos', label: 'Photos', icon: '📷' },
  { href: '/videos', label: 'Videos', icon: '🎬' },
  { href: '/contacts', label: 'Contacts', icon: '👥' },
  { href: '/call-logs', label: 'Call Logs', icon: '📞' },
  { href: '/locations', label: 'Locations', icon: '📍' },
  { href: '/devices', label: 'Devices', icon: '📱' },
  { href: '/sync-logs', label: 'Sync Logs', icon: '🔄' },
  { href: '/settings', label: 'Settings', icon: '⚙️' },
];

export function Sidebar({ active }: { active: string }) {
  return (
    <aside className="w-60 bg-brand-900 text-white min-h-screen p-4 flex flex-col gap-1">
      <div className="px-3 py-4 mb-4 border-b border-brand-700">
        <div className="text-lg font-bold">🛡️ Guardian Vault</div>
        <div className="text-xs text-brand-300">Admin Dashboard</div>
      </div>
      {NAV.map((item) => (
        <Link
          key={item.href}
          href={item.href}
          className={`flex items-center gap-3 px-3 py-2 rounded-md text-sm ${
            active === item.href
              ? 'bg-brand-600 text-white'
              : 'text-brand-200 hover:bg-brand-800'
          }`}
        >
          <span>{item.icon}</span>
          <span>{item.label}</span>
        </Link>
      ))}
      <div className="mt-auto pt-4 border-t border-brand-700">
        <form action="/auth/signout" method="post">
          <button type="submit" className="btn-ghost text-brand-200 w-full">
            Sign out
          </button>
        </form>
      </div>
    </aside>
  );
}

export function PageShell({
  title,
  active,
  children,
}: {
  title: string;
  active: string;
  children: React.ReactNode;
}) {
  return (
    <div className="flex min-h-screen">
      <Sidebar active={active} />
      <main className="flex-1 p-8">
        <h1 className="text-2xl font-bold mb-6 text-slate-900">{title}</h1>
        {children}
      </main>
    </div>
  );
}
