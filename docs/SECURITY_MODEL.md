# HostelCart — Security, Privacy & RBAC Model

**Version:** 1.0  
**Status:** Phase 0 Baseline  
**Core Rule:** Default-deny everything. Enforce privacy and authorization in Firestore Security Rules and trusted Cloud Functions — never only in client UI.

---

## 1. Security Baseline

- **Default Deny:** Root rule `allow read, write: if false;` in `firestore.rules` and `storage.rules`.
- **Authentication Required:** All non-public reads require `request.auth != null`.
- **App Check:** Enabled in monitor mode during Phase 2 (`dev`/`staging`), switched to enforced mode before production release (Play Integrity on Android, reCAPTCHA Enterprise on web).
- **No Client-Trusted Fields:** Clients can never set `role`, `adminRole`, `combinedSubtotalPaise`, `targetReached`, `status`, `contributionAmountPaise`, `ticket.priority`, or `ticket.status`.
- **No Unaudited Admin Secrets:** Never use a client-writable `isAdmin` field; admin access requires **both** a Firebase Auth custom claim (`request.auth.token.adminRole`) **and** an active document in `adminUsers/{uid}`.

---

## 2. Private Cart Mode — Threat Model & Controls

| Threat | Control | Verification Test |
|---|---|---|
| Participant A reads Participant B's private items via Firestore SDK | Separate `privateItems/` collection; rule restricts read to `ownerUid` or consented `checkoutCoordinatorUid` | Emulator negative test: denied |
| Group creator bypasses participant privacy | Creator has **no** implicit read access to `privateItems/` | Emulator negative test: denied |
| Coordinator reads private items before consent | Rule checks `consents/{ownerUid}_{coordinatorUid}.status == 'GRANTED'` AND group in allowed checkout state | Emulator negative test: denied |
| Consent reused across orders | Consent doc lives inside `groupOrders/{groupId}/consents/` and explicitly binds `groupId` + `ownerUid` + `coordinatorUid` | Emulator negative test: denied |
| Item count leaked via `publicContributions/` | Schema explicitly forbids item count, names, quantities, URLs, and notes in `publicContributions/` and `participants/` | Schema + unit test |
| Private product name leaked in FCM push notification | Cloud Functions emit generic templates (*"A participant updated their contribution"*) | Unit test on payload builder |
| Private product name logged in Analytics or Crashlytics | Strict allowlist of generic analytics event keys; log scrubbing | Code review + unit test |
| Public invite page leaks cart items | `resolveInvitePreview` returns only `publicTitle`, `platformId`, `targetAmountPaise` | Integration test |
| Support agent browses private items routinely | Support agents have **no** read rule on `privateItems/` | Emulator negative test: denied |

---

## 3. Firestore Rules Access Matrix

| Path | Read | Create / Update / Delete |
|---|---|---|
| `users/{uid}` | Owner or authorized admin | Safe profile fields only by owner; role/status/policy via Cloud Functions |
| `communities/{id}` | Authenticated | Cloud Functions (`ADMIN`/`SUPER_ADMIN`) |
| `groupOrders/{groupId}` | Active member of group, or scoped admin (metadata) | Cloud Functions only |
| `.../participants/{uid}` | Active member of group | Cloud Functions only |
| `.../publicContributions/{uid}` | Active member of group | Cloud Functions only |
| `.../privateItems/{itemId}` | `ownerUid == auth.uid` OR (`checkoutCoordinatorUid == auth.uid` AND active `GRANTED` consent AND allowed checkout state) | Cloud Functions only |
| `.../consents/{consentId}` | `ownerUid`, designated `coordinatorUid`, or audited `SUPER_ADMIN` | Cloud Functions only |
| `.../events`, `paymentRecords`, `reconciliations` | Active member of group | Cloud Functions only |
| `inviteTokens/{tokenHash}` | **Denied to clients** | Cloud Functions only |
| `notifications/{id}` | `recipientUid == auth.uid` | Owner may mark `read: true` only; creation via Cloud Functions |
| `supportTickets/{ticketId}` | `createdByUid == auth.uid` or assigned `SUPPORT_AGENT`/`ADMIN`/`SUPER_ADMIN` | Cloud Functions only |
| `.../messages/{messageId}` | Creator (where `isInternal == false`) or assigned agent/admin | Cloud Functions only |
| `.../auditEvents/{eventId}` | Assigned agent/admin | Cloud Functions only (append-only) |
| `reports/{reportId}` | Reporter or `MODERATOR`/`ADMIN`/`SUPER_ADMIN` | Cloud Functions only |
| `platformConfigs/{id}` | Authenticated | Cloud Functions (`ADMIN`/`SUPER_ADMIN`) |
| `adminUsers/{uid}` | Self or `SUPER_ADMIN` | Cloud Functions / Admin SDK (`SUPER_ADMIN` only) |
| `adminAuditLogs/{logId}` | `SUPER_ADMIN` / `ADMIN` / scoped `ANALYST` | Cloud Functions only (append-only) |
| `legalDocuments/{ver}` | Public (published only) or admin | Cloud Functions (`ADMIN`/`SUPER_ADMIN`) |
| `idempotencyKeys`, `rateLimits` | **Denied to clients** | Cloud Functions only |

---

## 4. Admin Role-Permission Matrix (Least Privilege)

| Capability | `SUPER_ADMIN` | `ADMIN` | `SUPPORT_AGENT` | `MODERATOR` | `ANALYST` |
|---|:---:|:---:|:---:|:---:|:---:|
| Overview aggregate metrics | Yes | Yes | Scoped | Scoped | Yes |
| Provision / revoke admin roles | Yes | No | No | No | No |
| Manage users (suspend / reactivate) | Yes | Yes | View limited | Suspend only | No |
| Process account deletions | Yes | Yes | No | No | No |
| Communities & verification | Yes | Yes | View | Flag/disable | View |
| Group metadata (no private items) | Yes | Yes | Ticket-linked | Flagged | Aggregate |
| Private cart items | Audited break-glass only | No | No | No | No |
| Support tickets & internal notes | Yes | Yes | Assigned | View | No |
| Abuse reports | Yes | Yes | Escalate | Yes | No |
| Send push notifications (FCM) | Yes | Yes (confirmed) | No | No | No |
| Platform config & feature flags | Yes | Yes | No | No | No |
| Legal document versions | Yes | Yes | No | No | No |
| Website & backend monitoring | Yes | Yes | No | No | View |
| Security & audit logs | Yes | View | No | No | Anonymized |

---

## 5. Storage Security Rules Design

- Support ticket attachments stored under `support/{ticketId}/{uid}/{filename}`.
- Allowed MIME types: `image/jpeg`, `image/png`, `image/webp`, `application/pdf`.
- Maximum file size: `5 MB` per file.
- Authenticated owner can upload only to their own ticket path; reads restricted to owner and authorized support/admin roles.
- Profile avatars (optional): `avatars/{uid}/{filename}`, image MIME types only, max `2 MB`.

---

## 6. Data Minimization, Retention & Account Deletion

- **Never Collect:** Aadhaar/government IDs, precise GPS location, UPI PINs, OTPs, bank/card credentials, or retailer passwords.
- **Retention Schedule (to be finalized with legal counsel before launch):**
  - Expired/revoked `inviteTokens`: short TTL cleanup (e.g., 30 days).
  - Old `notifications`: configurable cleanup (e.g., 90 days).
  - `supportTickets` & `adminAuditLogs`: retained for documented operational/legal compliance window with restricted access.
  - Account deletion: supported **both in-app and on the public website**. Re-authentication required for sensitive operations; personal data deleted or anonymized while documenting any lawfully retained records.
- **Audit Logging:** Every admin auth event, role change, suspension, ticket mutation, config change, broadcast, and exceptional record access writes an append-only `adminAuditLogs` record (zero passwords, tokens, or OTPs).

---

## 7. Mandatory Emulator Security Tests (Phase 6 Gate)

1. Unauthenticated read/write to any protected collection → **DENIED**.
2. Non-member reading `groupOrders`, `participants`, or `publicContributions` → **DENIED**.
3. Participant A reading Participant B's `privateItems` (hidden) → **DENIED**.
4. Creator reading a participant's `privateItems` (hidden, no consent) → **DENIED**.
5. Coordinator reading `privateItems` without `GRANTED` consent → **DENIED**.
6. Coordinator reading `privateItems` with `WITHDRAWN` or wrong-order consent → **DENIED**.
7. Coordinator reading `privateItems` with valid `GRANTED` consent in checkout state → **ALLOWED**.
8. Client writing directly to `groupOrders`, `publicContributions`, `adminUsers`, or `adminAuditLogs` → **DENIED**.
9. User attempting to escalate their own `role` or `ticket.priority` → **DENIED**.
10. Support agent reading `privateItems` directly → **DENIED**.
11. Ticket creator reading `isInternal: true` message → **DENIED**.
12. Ordinary student accessing admin routes/functions → **DENIED**.
