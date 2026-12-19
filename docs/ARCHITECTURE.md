# HostelCart — System Architecture

**Version:** 1.0  
**Status:** Phase 0 Baseline  
**Source of Truth:** [`HostelCart_PRD_Development_Blueprint.md`](HostelCart_PRD_Development_Blueprint.md)  
**Design System:** [`hostelcart_design_system.md`](hostelcart_design_system.md)

---

## 1. Product Boundary

HostelCart (*"Shop Together. Save Together. No Unnecessary Items."*) is an **Android-first collaborative group-shopping coordination application** for hostel residents, university students, PG residents, and local communities.

It does **not**:
- Place orders automatically on retailer platforms (Zepto, Blinkit, Swiggy Instamart, Flipkart Minutes, Amazon Now, Other).
- Scrape retailer apps/websites or use unofficial/reverse-engineered APIs.
- Hold user money, operate a wallet, process escrow, or guarantee refunds/deliveries.
- Store retailer login credentials, OTPs, UPI PINs, or bank/card details.

---

## 2. Monorepo Structure

```text
hostelcart/
├── android_app/                # Flutter (Dart) Android-first app
│   ├── android/
│   ├── assets/                 # images, icons, fonts
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── core/               # config, constants, errors, routing, theme (M3), utils, widgets
│   │   ├── data/               # models, repositories, services
│   │   ├── features/           # auth, onboarding, home, profile, communities, group_orders,
│   │   │                       # cart_items, privacy, cost_splitting, checkout, order_history,
│   │   │                       # notifications, support, legal
│   │   └── shared/
│   ├── test/
│   └── integration_test/
├── public_website/             # React + Vite lightweight public site (no full shopping app)
├── admin_dashboard/            # Separate React + Vite secure admin web app (MFA + RBAC)
├── functions/                  # TypeScript Cloud Functions (trusted backend logic)
│   └── src/
│       ├── auth/
│       ├── groups/
│       ├── cart/
│       ├── privacy/
│       ├── billing/
│       ├── checkout/
│       ├── support/
│       ├── notifications/
│       ├── admin/
│       └── health/
├── firebase/
│   ├── firestore.rules         # Default-deny Firestore Security Rules
│   ├── firestore.indexes.json  # Composite indexes
│   ├── storage.rules           # Attachment upload validation
│   └── firebase.json           # Multi-target Hosting + Emulator Suite config
├── docs/
│   ├── HostelCart_PRD_Development_Blueprint.md
│   ├── hostelcart_design_system.md
│   ├── ARCHITECTURE.md
│   ├── FIRESTORE_SCHEMA.md
│   ├── SECURITY_MODEL.md
│   ├── SCREEN_FLOW.md
│   └── IMPLEMENTATION_BACKLOG.md
├── tests/                      # Firebase Emulator Suite security & integration tests
├── AGENTS.md                   # Project-level engineering & safety rules
└── README.md
```

> **Legacy Web Prototype Note:** The existing root React/Vite prototype (`src/`, `package.json`) built against the earlier `HostelCart_PRD.md` remains untouched until approved for archival/migration in Phase 1.

---

## 3. High-Level System Diagram

```mermaid
flowchart TB
  subgraph Clients
    APP["Flutter Android App\n(Riverpod + GoRouter + M3)"]
    WEB["Public Website\n(React + Vite)\nStatic + App Links Fallback"]
    ADM["Admin Dashboard\n(React + Vite)\nDedicated Login + MFA"]
  end

  subgraph Firebase["Firebase Backend (dev / staging / prod)"]
    AUTH["Firebase Auth\n+ Custom Claims"]
    AC["Firebase App Check\n(Play Integrity / reCAPTCHA)"]
    FS["Cloud Firestore\n(Default-Deny Rules)"]
    FN["Cloud Functions\n(Trusted Transactions)"]
    ST["Firebase Storage\n(Scoped Attachments)"]
    FCM["Cloud Messaging\n(Privacy-Safe Push)"]
    OBS["Crashlytics + Analytics\n(Scrubbed Logs/Events)"]
  end

  subgraph External["Optional External Services"]
    EMAIL["Email Provider\n(Critical Ticket Alerts)"]
    UPTIME["Uptime Monitor\n(Public Site / Health)"]
    GCPMON["Cloud Monitoring\n& Budget Alerts"]
  end

  APP -->|Sign-In / Token| AUTH
  APP -->|Attestation| AC
  APP -->|Permitted Reads| FS
  APP -->|All State Mutations| FN

  WEB -->|Public Safe Preview\n& Account Deletion| FN

  ADM -->|Admin Auth + MFA| AUTH
  ADM -->|Scoped Admin Reads| FS
  ADM -->|Privileged Actions| FN

  FN --> FS
  FN --> ST
  FN --> FCM
  FN -.->|If Configured| EMAIL
  APP --> OBS
  UPTIME -.->|/health Endpoint| WEB
  GCPMON -.->|Metrics / Alerts| Firebase
```

---

## 4. Client Architectures

### 4.1 Flutter Android Application (`android_app/`)
- **Pattern:** Feature-first Clean Architecture (presentation → domain → data where complexity warrants it).
- **State Management:** Riverpod (`AsyncNotifier` / `StreamProvider` for Firestore listeners).
- **Navigation:** GoRouter with auth guards, onboarding/policy-consent redirect, and verified Android App Links (`/join/:token`).
- **UI & Design System:** Material Design 3 implementing [`hostelcart_design_system.md`](hostelcart_design_system.md):
  - Light canvas `#F5F7FA`, white cards, Navy `#102B46`, Cobalt Blue `#246BFD`, Mint `#19B887` (`#006C4D` text in light mode), Amber `#F2A93B`, Red `#D94A4A`.
  - Complete dark theme (`#0F1722` canvas).
  - `Inter` + `JetBrains Mono` with `tabular-nums` for all INR (`₹`) amounts.
  - Minimum `48dp` touch targets, 8-point spacing grid, hairline borders, status never communicated by color alone.
- **State Handling:** Every screen implements loading skeleton, empty, success, error, offline, and retry states.

### 4.2 Public Website (`public_website/`)
- Lightweight static React + Vite site hosted on Firebase Hosting.
- No duplicate full shopping application.
- Provides marketing pages, legal policies, app download links, Verified Android App Links (`/.well-known/assetlinks.json`), web-based account deletion request, and a **safe invitation fallback page** (`/join/:token`) that never exposes private cart details.

### 4.3 Admin Dashboard (`admin_dashboard/`)
- Completely separate React + Vite web application deployed on its own Hosting target/origin.
- Dedicated admin login page — never shared with student login.
- Protected by Firebase Auth custom claims (`adminRole`) + active `adminUsers/{uid}` allowlist + MFA (where supported).
- Enforces least-privilege access across 5 roles (`SUPER_ADMIN`, `ADMIN`, `SUPPORT_AGENT`, `MODERATOR`, `ANALYST`).

---

## 5. Backend & Trusted Functions Architecture

All state-changing operations affecting security, money, privacy, roles, or lifecycle execute through **Cloud Functions** with:
1. Authentication verification (`context.auth.uid`).
2. App Check verification (monitor mode in Phase 2, enforced before production).
3. Authorization & role validation (membership, creator, coordinator, or admin custom claim + `adminUsers`).
4. Group state machine validation.
5. Strict input validation & bounds checks (integer paise, quantity limits, safe URL allowlist).
6. Firestore transactions / batched writes for atomicity.
7. Idempotency keys to prevent duplicate mutations on retries.
8. Rate limiting (especially invite resolution, ticket creation, and broadcasts).
9. Server timestamps (`FieldValue.serverTimestamp()`).

### Planned Function Inventory

| Domain | Functions |
|---|---|
| **Auth / Profile** | `completeOnboarding`, `updateUserProfile`, `deleteAccountRequest` |
| **Groups & Invites** | `createGroupOrder`, `createInvite`, `resolveInvitePreview` (public safe), `joinGroup`, `revokeInvite`, `assignCoordinator` |
| **Cart & Totals** | `addCartItem`, `updateCartItem`, `removeCartItem`, `recalculateGroupTotals` |
| **Privacy & Consent** | `setPrivacyPreference`, `requestCoordinatorConsent`, `grantCoordinatorConsent`, `withdrawCoordinatorConsent` |
| **Billing & Locking** | `lockGroupOrder`, `unlockOrCancelGroupOrder`, `calculateChargeAllocation`, `expireStaleGroups` (scheduled) |
| **Checkout & Payments** | `recordPaymentStatus`, `startCheckout`, `recordExternalOrder`, `reconcileFinalBill`, `acknowledgeReconciliation` |
| **Support & Reports** | `createSupportTicket`, `replyToSupportTicket`, `updateSupportTicketStatus`, `createAbuseReport` |
| **Notifications** | `sendNotification`, `adminBroadcastNotification` |
| **Admin & Monitoring** | `provisionAdminUser`, `updateAdminRole`, `suspendUserAccount`, `updatePlatformConfig`, `publishLegalDocument`, `logAdminAuthEvent`, `healthCheck` |

---

## 6. Environment Separation

| Environment | Firebase Project | Purpose |
|---|---|---|
| **Local** | Firebase Emulator Suite | Unit tests, rules tests, rapid dev |
| **Development** | `hostelcart-dev` | Internal feature integration on real Android devices |
| **Staging** | `hostelcart-staging` | Pre-release QA, security testing, pilot rehearsals |
| **Production** | `hostelcart-prod` | Live users (strict manual approval before any deploy) |

**Rules:**
- Never test against production data.
- Never commit service-account JSONs, private keys, API secrets, or OTPs.
- Use Firebase Secret Manager / environment config for server secrets (e.g., email API key).

---

## 7. Notifications, Observability & Cost Controls

- **Push Notifications (FCM):** Privacy-safe payloads only — never include product names, URLs, notes, or raw ticket descriptions. FCM failure never breaks core cart/order writes.
- **Analytics:** Strictly generic events (`sign_up_completed`, `group_created`, `item_added` with no item name/URL, `privacy_mode_enabled`, `target_reached`, `group_locked`, `checkout_started`, `order_marked_placed`, `reconciliation_completed`, `support_ticket_created`).
- **Crashlytics:** Scrub emails, phone numbers, tokens, private item data, and support text from logs.
- **Monitoring Integrity:** The admin dashboard displays real monitoring data only when an integration (Cloud Monitoring, Uptime Check, Billing Export) is actually configured — otherwise it explicitly shows `"Monitoring integration not configured"`.
- **Cost Controls:** Paginated queries, bounded real-time listener lifetimes, image compression & size caps, Cloud Functions `maxInstances`/timeouts, and Google Cloud budget alerts on every project.
