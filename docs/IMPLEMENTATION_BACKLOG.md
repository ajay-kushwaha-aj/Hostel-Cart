# HostelCart — Phase-by-Phase Implementation Backlog

**Version:** 1.0  
**Status:** Phase 0 Complete — Ready for Phase 1 Approval

---

## Development Checklist

### Phase 0 — Requirements & Planning *(Current)*
- [x] Read `HostelCart_PRD_Development_Blueprint.md` and `hostelcart_design_system.md`
- [x] Inspect existing repository & identify gaps vs. new blueprint
- [x] Create `docs/ARCHITECTURE.md`
- [x] Create `docs/FIRESTORE_SCHEMA.md`
- [x] Create `docs/SECURITY_MODEL.md`
- [x] Create `docs/SCREEN_FLOW.md`
- [x] Create `docs/IMPLEMENTATION_BACKLOG.md`
- [x] Create `AGENTS.md`
- [ ] **Exit Gate:** Product owner approves Phase 0 docs & resolves open decisions below.

### Phase 1 — Local Development Setup & Monorepo Scaffold
- [ ] Verify Flutter, Dart, Android SDK, Firebase CLI (`flutter doctor -v`)
- [ ] Confirm handling of legacy root React prototype (archive to `legacy_web/` or leave in place)
- [ ] Scaffold `android_app/` (Flutter Android-first, Riverpod, GoRouter, feature-first layout)
- [ ] Implement Material Design 3 light & dark themes from `hostelcart_design_system.md` (`Inter`, `JetBrains Mono`, `tabular-nums`)
- [ ] Configure dev/staging/prod flavor configs & lint rules
- [ ] Scaffold empty `public_website/`, `admin_dashboard/`, `firebase/`, `tests/` directories
- [ ] **Tests:** `dart format`, `flutter analyze`, `flutter test`

### Phase 2 — Firebase Setup
- [ ] Create Firebase projects: `hostelcart-dev`, `hostelcart-staging`, `hostelcart-prod`
- [ ] Configure FlutterFire CLI for Android app IDs
- [ ] Enable selected Auth providers & Firestore region (e.g., `asia-south1`)
- [ ] Configure `firebase/firebase.json`, `firestore.rules` (default-deny), `storage.rules`, `firestore.indexes.json`
- [ ] Configure Emulator Suite & App Check (monitor mode)
- [ ] Enable budget alerts & billing controls
- [ ] **Tests:** Emulator initialization & default-deny rule smoke tests

### Phase 3 — Authentication & Profile
- [ ] Onboarding screens + policy version acceptance (`terms`, `privacy`)
- [ ] Selected sign-in methods + email verification
- [ ] Profile setup, editing & community selection/manual entry
- [ ] Logout & in-app account deletion entry (re-auth)
- [ ] **Tests:** Login success/cancel/error, profile ownership, policy consent enforcement

### Phase 4 — Group & Invitation System
- [ ] `createGroupOrder`, `createInvite`, `resolveInvitePreview`, `joinGroup`, `revokeInvite` Cloud Functions
- [ ] High-entropy hashed invite tokens + expiry + rate limiting
- [ ] Android share sheet & deep-link resolver
- [ ] Group list, details & real-time listeners
- [ ] **Tests:** Authorized/expired/revoked/non-member/duplicate/concurrent join tests

### Phase 5 — Cart & Product Management
- [ ] `addCartItem`, `updateCartItem`, `removeCartItem`, `recalculateGroupTotals`
- [ ] Integer paise math, quantity bounds, safe URL validation (no scraping)
- [ ] Optimistic conflict handling (`version`) & target progress bar
- [ ] **Tests:** Subtotal accuracy, invalid inputs rejected, cross-user edit denied, concurrency

### Phase 6 — Private Cart Mode *(Mandatory Pilot Gate)*
- [ ] Enforce split `publicContributions/` vs `privateItems/` collections
- [ ] Per-user `hideProductsFromParticipants` toggle
- [ ] `setPrivacyPreference`, `requestCoordinatorConsent`, `grantCoordinatorConsent`, `withdrawCoordinatorConsent`
- [ ] Owner vs participant UI variants (no item count leaked)
- [ ] Privacy-safe notifications & analytics payloads
- [ ] **Tests:** All 12 negative authorization tests in Firebase Emulator Suite

### Phase 7 — Charge Splitting & Locking
- [ ] Equal, proportional, and custom splitting with deterministic integer remainder allocation
- [ ] Item-specific adjustments/discounts & calculation breakdown UI
- [ ] `lockGroupOrder`, `unlockOrCancelGroupOrder`, cart snapshot, scheduled `expireStaleGroups`
- [ ] **Tests:** Sum equals total, remainder determinism, zero subtotal, idempotent lock, unauthorized lock rejected

### Phase 8 — Checkout Coordination & Reconciliation
- [ ] Assign coordinator & consent-filtered checkout checklist
- [ ] Supported deep-link handoff + manual checkout fallback (never claim automatic transfer)
- [ ] `recordPaymentStatus` (self-reported / acknowledged), `startCheckout`, `recordExternalOrder`, `reconcileFinalBill`
- [ ] **Tests:** Consent-gated checklist, invalid URL rejected, bill reconciliation updates shares, idempotency

### Phase 9 — Notifications & Support
- [ ] FCM integration + in-app notification center + user preferences
- [ ] Help & Support, Raise Complaint, Ticket Detail conversation
- [ ] `createSupportTicket`, `replyToSupportTicket`, `updateSupportTicketStatus`, `createAbuseReport`
- [ ] Critical ticket admin alerts (dashboard highlight, FCM, optional email)
- [ ] **Tests:** Ticket isolation, user cannot alter priority/status, internal notes hidden, privacy-safe push

### Phase 10 — Public Website & Admin Dashboard
- [ ] `public_website/`: 11 pages, SEO, Android App Links (`assetlinks.json`), `/join/:token` safe fallback, `/delete-account`
- [ ] `admin_dashboard/`: dedicated admin login + MFA + 5-role RBAC + 15 sidebar modules
- [ ] Trusted custom-claim provisioning script & append-only `adminAuditLogs`
- [ ] Website `/health` endpoint & real-only monitoring states (`"Monitoring integration not configured"` fallback)
- [ ] **Tests:** Web lint/build/route tests, admin RBAC negative tests, ticket workflow E2E

### Phase 11 — QA, Security & Closed Pilot
- [ ] Full unit, widget, integration & Emulator security test runs
- [ ] Multi-device Android testing (≥5 devices)
- [ ] Enforce App Check after monitor-mode verification
- [ ] Accessibility, offline/network, load & cost review
- [ ] Legal review of Privacy Policy, Terms & Refund info + Google Play Data Safety review
- [ ] Closed hostel pilot & feedback review

### Phase 12 — Release & Monitoring
- [ ] Signed Android App Bundle (AAB)
- [ ] Play Console listing, privacy policy URL, Data Safety, account deletion verification
- [ ] Crashlytics, monitoring & budget alerts live
- [ ] Internal/closed testing → gradual production rollout

---

## External Integrations & Billing Requirements

| Service | Purpose | Billing / Requirement |
|---|---|---|
| Firebase Blaze Plan | Cloud Functions, scheduled jobs, outbound alerts, log exports | Required before deploying Functions |
| Domain + DNS | Public site, admin subdomain, App Links, `support@` / `privacy@` / `grievance@` | Custom domain ownership |
| Email Provider (optional) | Critical privacy/security complaint alerts | Resend / SendGrid / Postmark + Secret Manager |
| Uptime Monitor (optional) | Public website availability & latency | Cloud Monitoring Uptime Check or UptimeRobot |
| Google Play Console | Play Integrity (App Check) & Android distribution | Developer account |
| Legal Counsel | DPDP Act, Terms, refund disclaimers & retention schedule | Required before public launch |

---

## Unresolved Decisions (Resolve Before Production)

1. Legacy root React prototype disposition (`legacy_web/` vs keep in root).
2. Enabled Auth providers (Google Sign-In, Email/Password, or Email-Link).
3. Exact legal operator name, business contact details, and domain.
4. Minimum user age / eligibility (with legal review).
5. Community verification policy (unverified labels vs manual admin verification).
6. Default group expiry (e.g., 2 hours) and max participant limit (e.g., 15).
7. Lock/cancel authority (creator only vs creator + assigned coordinator).
8. Consent withdrawal behavior after lock (revert to `AWAITING_CONSENTS` vs cancel participant items).
9. Final charge allocation rounding rule & default tie-breaker.
10. Support staffing & published response targets.
11. Data retention windows per collection.
12. Firestore region (recommended `asia-south1` Mumbai for India latency) & Play Store account ownership.
