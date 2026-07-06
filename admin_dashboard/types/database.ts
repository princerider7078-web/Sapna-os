/// Shared TypeScript types for the admin dashboard.
/// Mirror the Supabase row shapes from the Flutter app.

export type Profile = {
  id: string;
  email: string;
  display_name: string | null;
  is_admin: boolean;
  created_at: string;
  updated_at: string;
};

export type Device = {
  id: string;
  user_id: string;
  device_name: string;
  device_model: string | null;
  os_version: string | null;
  fcm_token: string | null;
  is_active: boolean;
  last_seen_at: string | null;
  created_at: string;
  updated_at: string;
};

export type Photo = {
  id: string;
  user_id: string;
  device_id: string | null;
  file_name: string;
  size_bytes: number;
  hash: string;
  mime_type: string;
  captured_at: string | null;
  storage_path: string;
  is_deleted: boolean;
  created_at: string;
  updated_at: string;
  synced_at: string | null;
};

export type Video = Omit<Photo, 'mime_type'> & {
  mime_type: string;
  duration_sec: number | null;
};

export type Contact = {
  id: string;
  user_id: string;
  device_id: string | null;
  display_name: string;
  phone_numbers: string[];
  emails: string[];
  hash: string;
  is_deleted: boolean;
  version: number;
  created_at: string;
  updated_at: string;
  synced_at: string | null;
};

export type CallLog = {
  id: string;
  user_id: string;
  device_id: string | null;
  call_type: 'incoming' | 'outgoing' | 'missed' | 'rejected' | 'blocked';
  phone_number: string;
  contact_name: string | null;
  duration_sec: number;
  occurred_at: string;
  hash: string;
  created_at: string;
  synced_at: string | null;
};

export type LocationPoint = {
  id: string;
  user_id: string;
  device_id: string | null;
  latitude: number;
  longitude: number;
  accuracy_m: number | null;
  altitude_m: number | null;
  speed_mps: number | null;
  heading_deg: number | null;
  captured_at: string;
  source: 'foreground' | 'background' | 'manual';
  hash: string;
  created_at: string;
  synced_at: string | null;
};

export type SyncLog = {
  id: string;
  user_id: string;
  device_id: string | null;
  activity: string;
  resource_type: string | null;
  status: 'success' | 'failed' | 'skipped';
  details: Record<string, unknown> | null;
  created_at: string;
};

export type Settings = {
  id: string;
  user_id: string;
  auto_backup: boolean;
  wifi_only: boolean;
  mobile_data_allowed: boolean;
  theme_mode: 'light' | 'dark' | 'system';
  sync_frequency_sec: number;
  notifications_enabled: boolean;
  updated_at: string;
};

export type DashboardStats = {
  users: number;
  devices: number;
  activeDevices: number;
  photos: number;
  videos: number;
  contacts: number;
  callLogs: number;
  locationPoints: number;
  syncLogs: number;
  storageBytes: number;
  failedSyncs24h: number;
};
