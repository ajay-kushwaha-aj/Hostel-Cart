# HostelCart — Complete Screen & Page Flow Map

**Version:** 1.0  
**Status:** Phase 0 Baseline  
**Design System:** [`hostelcart_design_system.md`](hostelcart_design_system.md)

---

## 1. Flutter Android Application (`android_app/`)

### Bottom Navigation (4 Primary Tabs)
1. **Home** — Greeting, Create Group, Join with Link/Code, active groups, recent activity.
2. **My Orders** — Active, completed, and cancelled group orders.
3. **Groups** — Joined communities, group invitations, and memberships.
4. **Notifications** — Privacy-safe app, order, consent, and support updates.
*(Profile is accessed from the app bar avatar; Help & Support is accessed from Profile and relevant order screens.)*

### Primary User Flow Diagram

```mermaid
flowchart TD
  SPLASH["1. Splash / Init"] --> ONB["2. Onboarding"]
  SPLASH --> AUTH["3. Login / Sign-Up"]
  SPLASH --> HOME["5. Home Tab"]

  ONB --> AUTH
  AUTH --> PROFSETUP["4. Profile Setup\n+ Community + Policy Consent"]
  PROFSETUP --> HOME

  HOME --> CREATE["6. Create Group"]
  HOME --> JOIN["7. Join Group / Invite Resolver"]
  HOME --> GROUP["8. Group Details / Live Cart"]
  HOME --> PROF["22. Profile & Settings"]

  CREATE --> GROUP
  JOIN --> GROUP

  GROUP --> ITEM["9. Add / Edit Product"]
  GROUP --> PCONTRIB["10. Participant Contribution View"]
  GROUP --> PRIV["11. Privacy Settings\n(Private Cart Mode)"]
  GROUP --> SPLIT["12. Charge Split Settings"]
  GROUP --> LOCK["13. Lock Confirmation"]
  GROUP --> CONSENT["14. Coordinator Consent Screen"]
  GROUP --> CHECKOUT["15. Checkout Checklist"]
  CHECKOUT --> RECON["16. Final Bill Reconciliation"]
  RECON --> ORDER["17. Order Detail / Status"]

  HOME --> NOTIF["18. Notifications Tab"]
  PROF --> HELP["19. Help & Support"]
  HELP --> RAISE["20. Raise Complaint"]
  HELP --> TICKET["21. Ticket Detail / Conversation"]
  PROF --> LEGAL["23. Privacy Policy\n24. Terms & Conditions"]
  PROF --> DEL["25. Account Deletion Request"]
```

### Complete Flutter Screen Inventory (30 Screens)

| # | Screen | Priority | Access |
|---:|---|---|---|
| 1 | Splash / app initialization | P0 | Public |
| 2 | Onboarding | P0 | Public |
| 3 | Login / sign-up | P0 | Public |
| 4 | Profile setup (name, optional community, policy consent) | P0 | Authenticated |
| 5 | Home (tab) | P0 | Authenticated |
| 6 | Create group | P0 | Authenticated |
| 7 | Join group / invite resolver | P0 | Authenticated |
| 8 | Group details / live cart | P0 | Group Member |
| 9 | Add / edit product | P0 | Item Owner (open state) |
| 10 | Participant contribution view | P0 | Group Member (privacy-filtered) |
| 11 | Privacy settings / Private Cart Mode | P0 | Participant (own) |
| 12 | Charge split settings (proportional / equal / custom) | P0 | Group Member (creator sets) |
| 13 | Lock confirmation | P0 | Creator / Authorized Coordinator |
| 14 | Coordinator consent screen | P0 | Owner / Coordinator |
| 15 | Checkout checklist | P0 | Coordinator (consent-filtered) |
| 16 | Final bill reconciliation | P0 | Coordinator + Participants |
| 17 | Order detail / status | P0 | Group Member |
| 18 | Notifications (tab) | P0 | Authenticated |
| 19 | Help & Support | P0 | Authenticated |
| 20 | Raise complaint | P0 | Authenticated |
| 21 | Ticket detail / conversation | P0 | Ticket Creator |
| 22 | Profile and settings | P0 | Authenticated |
| 23 | Privacy Policy | P0 | Public / Authenticated |
| 24 | Terms & Conditions | P0 | Public / Authenticated |
| 25 | Account deletion request | P0 | Authenticated (re-auth) |
| 26 | FAQ | P1 | Public / Authenticated |
| 27 | Feedback / rating | P1 | Authenticated |
| 28 | Referral / invite history | P2 | Authenticated |
| 29 | Premium plan (future) | P2 | Authenticated |
| 30 | Sponsored offers (future) | P2 | Authenticated |

---

## 2. Public Website (`public_website/`) — 11 Pages

| Route | Page | Purpose |
|---|---|---|
| `/` | Home | Value proposition & app download CTA |
| `/about` | About HostelCart | Product story & mission |
| `/how-it-works` | How It Works | Step-by-step coordination explanation |
| `/download` | Download Application | Play Store / trusted distribution link |
| `/faq` | FAQ | Common student & privacy questions |
| `/contact` | Contact & Support | Support channels & response expectations |
| `/privacy-policy` | Privacy Policy | Versioned data practices |
| `/terms` | Terms & Conditions | Usage terms & disclaimers |
| `/refunds` | Cancellation & Refund Info | Coordination-only role explanation |
| `/delete-account` | Account Deletion | Web deletion request for uninstalled users |
| `/join/:token` | Safe Invitation Fallback | Public metadata only (title, platform, target, install link) + Android App Links |
| `*` | Not Found (404) | Friendly fallback & navigation |

---

## 3. Admin Dashboard (`admin_dashboard/`) — Auth + 15 Sidebar Modules

### Auth Routes
- `/login` — Dedicated Admin Login (Firebase Auth + MFA)
- `/forgot-password` — Admin password recovery
- `/unauthorized` — Access denied screen (missing claim / inactive allowlist)
- `/session-expired` — Re-authentication prompt

### Sidebar Navigation
1. **Overview** — Real operational metrics & health indicators
2. **Users** — Search, filter, suspend/reactivate, deletion requests
3. **Communities** — Metadata, verification status, moderation
4. **Group Orders** — Metadata & lifecycle only (no private items)
5. **Complaints & Support** — Queue, filters, assignment, replies, internal notes, escalation, audit trail
6. **Abuse Reports** — User/group/community moderation queue
7. **Notifications** — Audience targeting, preview, confirmation, FCM broadcast history
8. **Website Monitoring** — Availability, response time, HTTP status, incidents (or unconfigured notice)
9. **Firebase & Backend Monitoring** — Real Cloud Monitoring / Crashlytics / usage metrics (or unconfigured notice)
10. **Login & Security Logs** — Admin auth & failed login monitoring
11. **Platform Configuration** — Retailers, suggested targets, expiry defaults, feature flags, maintenance mode
12. **Legal Documents** — Draft/publish versioned Privacy Policy, Terms, Refund Info
13. **Admin Management** — Provision/revoke admin roles (`SUPER_ADMIN` only)
14. **Audit Logs** — Append-only sensitive action viewer
15. **Settings** — Admin preferences, security & session info
