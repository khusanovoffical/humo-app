export interface AdminFunctionDef {
  id: number;
  key: string;
  label: string;
  category: 'users' | 'analytics' | 'messaging' | 'content' | 'system';
}

/// All 30 Telegram Admin Panel functions.
export const ADMIN_FUNCTIONS: AdminFunctionDef[] = [
  { id: 1, key: 'dashboard', label: 'Dashboard (Users / Today / Week)', category: 'analytics' },
  { id: 2, key: 'dau_wau_mau', label: 'DAU / WAU / MAU', category: 'analytics' },
  { id: 3, key: 'user_list', label: 'User List & Search', category: 'users' },
  { id: 4, key: 'user_card', label: 'User Card (Profile & Band)', category: 'users' },
  { id: 5, key: 'block_user', label: 'Block / Unblock User', category: 'users' },
  { id: 6, key: 'delete_user', label: 'Delete User & Data', category: 'users' },
  { id: 7, key: 'revoke_sessions', label: 'Revoke Sessions / Force Logout', category: 'users' },
  { id: 8, key: 'device_limit', label: 'Device Limit per User', category: 'users' },
  { id: 9, key: 'user_activity', label: 'Per-User Activity Log', category: 'users' },
  { id: 10, key: 'user_progress', label: 'Per-User Progress & Band by Skill', category: 'users' },
  { id: 11, key: 'streaks', label: 'Streaks & Daily Goal Completion', category: 'analytics' },
  { id: 12, key: 'broadcast', label: 'Broadcast Message', category: 'messaging' },
  { id: 13, key: 'segmented_msg', label: 'Segmented Message (Lang/Band/Inactive)', category: 'messaging' },
  { id: 14, key: 'scheduled_announce', label: 'Scheduled Announcements', category: 'messaging' },
  { id: 15, key: 'new_registrations', label: 'New Registrations Feed', category: 'users' },
  { id: 16, key: 'leaderboard', label: 'Leaderboard', category: 'analytics' },
  { id: 17, key: 'inactive_reminder', label: 'Inactive Users & Reminder', category: 'messaging' },
  { id: 18, key: 'min_app_version', label: 'Minimum App Version / Force Update', category: 'system' },
  { id: 19, key: 'add_reading', label: 'Add Reading List (JSON -> GitHub)', category: 'content' },
  { id: 20, key: 'add_listening', label: 'Add Listening Pack / Audio URL', category: 'content' },
  { id: 21, key: 'add_vocab', label: 'Add Vocabulary List', category: 'content' },
  { id: 22, key: 'add_productive', label: 'Add Writing/Speaking/Translation', category: 'content' },
  { id: 23, key: 'content_manager', label: 'Content Manager (List/Edit/Rollback)', category: 'content' },
  { id: 24, key: 'weak_area_analytics', label: 'Global Weak-Area Analytics', category: 'analytics' },
  { id: 25, key: 'feedback_inbox', label: 'Feedback Inbox & Reply', category: 'messaging' },
  { id: 26, key: 'export_csv', label: 'Export CSV', category: 'analytics' },
  { id: 27, key: 'backup_now', label: 'Backup Now to Private GitHub Repo', category: 'system' },
  { id: 28, key: 'admin_roles_audit', label: 'Admin Roles & Audit Log', category: 'system' },
  { id: 29, key: 'secrets_rotation', label: 'Secrets Rotation & Maintenance Mode', category: 'system' },
  { id: 30, key: 'logs_flags_invites', label: 'Crash Logs, Feature Flags & Invites', category: 'system' },
];

export function isWhitelistedAdmin(telegramId: number, envIds: string | undefined): boolean {
  if (!envIds) return false;
  const allowed = envIds
    .split(',')
    .map((s) => Number(s.trim()))
    .filter((n) => Number.isFinite(n));
  return allowed.includes(telegramId);
}
