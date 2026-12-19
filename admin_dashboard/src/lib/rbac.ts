export type AdminRole =
  | 'SUPER_ADMIN'
  | 'ADMIN'
  | 'SUPPORT_AGENT'
  | 'MODERATOR'
  | 'ANALYST';

export interface AdminNavItem {
  path: string;
  label: string;
  allowedRoles: AdminRole[];
  description: string;
}

const ALL_ROLES: AdminRole[] = [
  'SUPER_ADMIN',
  'ADMIN',
  'SUPPORT_AGENT',
  'MODERATOR',
  'ANALYST',
];

export const ADMIN_NAV_ITEMS: AdminNavItem[] = [
  { path: 'overview', label: 'Overview', allowedRoles: ALL_ROLES, description: 'Aggregate operational metrics from real backend sources only.' },
  { path: 'users', label: 'Users', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'SUPPORT_AGENT', 'MODERATOR'], description: 'Search users, review status, suspend/reactivate with reason, and process deletion requests.' },
  { path: 'communities', label: 'Communities', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'SUPPORT_AGENT', 'MODERATOR', 'ANALYST'], description: 'Manage community metadata and verification status.' },
  { path: 'group-orders', label: 'Group Orders', allowedRoles: ALL_ROLES, description: 'Metadata and lifecycle monitoring only. Private cart items remain protected.' },
  { path: 'complaints', label: 'Complaints & Support', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'SUPPORT_AGENT', 'MODERATOR'], description: 'Ticket queue, assignment, replies, internal notes, escalation, and audit history.' },
  { path: 'reports', label: 'Abuse Reports', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'SUPPORT_AGENT', 'MODERATOR'], description: 'Review user, group, and community abuse reports.' },
  { path: 'notifications', label: 'Notifications', allowedRoles: ['SUPER_ADMIN', 'ADMIN'], description: 'Privacy-safe FCM broadcasts with rate limits and confirmation.' },
  { path: 'website-monitoring', label: 'Website Monitoring', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'ANALYST'], description: 'Public website availability, latency, and health endpoint status.' },
  { path: 'backend-monitoring', label: 'Firebase & Backend Monitoring', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'ANALYST'], description: 'Cloud Monitoring, Crashlytics, and Functions metrics.' },
  { path: 'security-logs', label: 'Login & Security Logs', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'ANALYST'], description: 'Admin authentication, failed login, and session events.' },
  { path: 'platform-config', label: 'Platform Configuration', allowedRoles: ['SUPER_ADMIN', 'ADMIN'], description: 'Retailer options, suggested planning targets, expiry defaults, and feature flags.' },
  { path: 'legal-documents', label: 'Legal Documents', allowedRoles: ['SUPER_ADMIN', 'ADMIN'], description: 'Draft and publish versioned Privacy Policy, Terms, and Refund Info.' },
  { path: 'admin-management', label: 'Admin Management', allowedRoles: ['SUPER_ADMIN'], description: 'Provision or revoke admin roles (SUPER_ADMIN only).' },
  { path: 'audit-logs', label: 'Audit Logs', allowedRoles: ['SUPER_ADMIN', 'ADMIN', 'ANALYST'], description: 'Append-only sensitive action audit trail.' },
  { path: 'settings', label: 'Settings', allowedRoles: ALL_ROLES, description: 'Session info, MFA policy, and admin preferences.' },
];

export function canAccessModule(role: AdminRole, modulePath: string): boolean {
  const item = ADMIN_NAV_ITEMS.find((i) => i.path === modulePath);
  return item ? item.allowedRoles.includes(role) : false;
}
