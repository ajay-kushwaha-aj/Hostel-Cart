import React from 'react';
import { NavLink, Navigate, Route, Routes, useParams } from 'react-router-dom';
import { ADMIN_NAV_ITEMS, AdminNavItem } from './lib/rbac';

const MONITORING_PATHS = new Set([
  'overview',
  'website-monitoring',
  'backend-monitoring',
]);

const AdminLoginPage: React.FC = () => (
  <div className="login-wrap">
    <div className="card">
      <h1 style={{ marginTop: 0, color: '#102b46', fontSize: 22 }}>
        HostelCart Admin Login
      </h1>
      <p style={{ fontSize: 13, color: '#535f70' }}>
        Authorized personnel only. Admin access requires a trusted Firebase Auth custom claim
        (<code>adminRole</code>), an active <code>adminUsers/{'{uid}'}</code> allowlist entry, and
        MFA where supported. No public admin registration exists.
      </p>
      <form
        onSubmit={(e) => {
          e.preventDefault();
          alert('Connect Firebase Admin Auth & custom claims before signing in.');
        }}
      >
        <label style={{ fontSize: 13, fontWeight: 600 }}>Work Email</label>
        <input type="email" required placeholder="admin@YOURDOMAIN" />
        <label style={{ fontSize: 13, fontWeight: 600 }}>Password</label>
        <input type="password" required placeholder="••••••••" />
        <button type="submit" style={{ width: '100%' }}>
          Sign In
        </button>
      </form>
    </div>
  </div>
);

const ModulePage: React.FC<{ item?: AdminNavItem }> = ({ item }) => {
  const { module } = useParams();
  const resolved = item ?? ADMIN_NAV_ITEMS.find((n) => n.path === module);
  if (!resolved) {
    return (
      <div className="card">
        <h1>Unauthorized or Unknown Module</h1>
        <p style={{ color: '#535f70', fontSize: 14 }}>
          You do not have permission to access this route.
        </p>
      </div>
    );
  }

  return (
    <div>
      <h1 style={{ marginTop: 0, color: '#102b46' }}>{resolved.label}</h1>
      <div className="card">
        <p style={{ marginTop: 0 }}>{resolved.description}</p>
        <p style={{ fontSize: 12, color: '#535f70' }}>
          Allowed roles: <code>{resolved.allowedRoles.join(', ')}</code>
        </p>
        {MONITORING_PATHS.has(resolved.path) ? (
          <div className="banner">
            <strong>Monitoring integration not configured.</strong> Configure Cloud Monitoring,
            Crashlytics exports, or an uptime provider before displaying live metrics. No
            placeholder or fabricated numbers are shown.
          </div>
        ) : (
          <div className="banner">
            Connect this dashboard to the <code>hostelcart-dev</code> / <code>staging</code> /{' '}
            <code>prod</code> Firebase project via trusted Cloud Functions to view and mutate live
            records.
          </div>
        )}
      </div>
    </div>
  );
};

const DashboardShell: React.FC = () => (
  <div className="shell">
    <aside className="sidebar" aria-label="Admin navigation">
      <h2>HostelCart Admin</h2>
      {ADMIN_NAV_ITEMS.map((item) => (
        <NavLink
          key={item.path}
          to={`/dashboard/${item.path}`}
          className={({ isActive }) => `nav-item${isActive ? ' active' : ''}`}
        >
          {item.label}
        </NavLink>
      ))}
    </aside>
    <main className="content">
      <Routes>
        <Route path=":module" element={<ModulePage />} />
        <Route path="*" element={<Navigate to="/dashboard/overview" replace />} />
      </Routes>
    </main>
  </div>
);

export const App: React.FC = () => (
  <Routes>
    <Route path="/login" element={<AdminLoginPage />} />
    <Route path="/unauthorized" element={<ModulePage />} />
    <Route path="/dashboard/*" element={<DashboardShell />} />
    <Route path="*" element={<Navigate to="/login" replace />} />
  </Routes>
);
