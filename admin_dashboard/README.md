# HostelCart — Admin Dashboard

Separate, secure React + Vite operational dashboard for HostelCart administrators (implemented in **Phase 10**).

Security requirements:
- Dedicated admin login page (separate from student login)
- Firebase Auth custom claims (`adminRole`) + active `adminUsers/{uid}` allowlist
- MFA required where supported
- 5 least-privilege roles: `SUPER_ADMIN`, `ADMIN`, `SUPPORT_AGENT`, `MODERATOR`, `ANALYST`
- Append-only `adminAuditLogs` for all sensitive actions
- Never fabricate monitoring metrics (`"Monitoring integration not configured"` when unavailable)
