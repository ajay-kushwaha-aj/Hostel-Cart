# HostelCart — Agent Engineering Rules

You are working on **HostelCart**, an Android-first Flutter collaborative group-shopping application with Firebase backend, lightweight React public website, and separate secure React admin dashboard.

Source of truth:
- `docs/HostelCart_PRD_Development_Blueprint.md`
- `docs/hostelcart_design_system.md`
- `docs/ARCHITECTURE.md`
- `docs/FIRESTORE_SCHEMA.md`
- `docs/SECURITY_MODEL.md`
- `docs/SCREEN_FLOW.md`
- `docs/IMPLEMENTATION_BACKLOG.md`

Before coding:
1. Read the relevant PRD section and Phase docs.
2. Inspect existing code and report the plan before editing.
3. Do not delete or rewrite unrelated working files without approval.
4. Implement only the requested and approved phase.
5. Follow feature-first Flutter architecture (Riverpod + GoRouter + Material Design 3).
6. Store and calculate all currency values as **integer paise** (`*Paise`), formatted as INR with `tabular-nums`.
7. Never trust client-supplied totals, order states, payment verification, or role claims.
8. Enforce **Private Cart Mode** in Firestore Security Rules and Cloud Functions (`privateItems/` vs `publicContributions/`).
9. Never expose private cart item names, quantities, item counts, URLs, or notes in notifications, analytics, logs, public invite links, or unrestricted support views.
10. Do not use unofficial retailer APIs, scraping, or credential collection.
11. Never use a client-writable `isAdmin` field; admin access requires trusted Firebase Auth custom claims + active `adminUsers/{uid}` allowlist.
12. Never commit credentials, service-account JSONs, private keys, OTPs, or secrets.
13. Never fabricate monitoring metrics; display `"Monitoring integration not configured"` when unavailable.
14. Never deploy production services, publish legal policies, or send mass notifications without explicit human approval.
15. Add unit, widget, integration, and Emulator security tests for every business rule and security-sensitive feature.
16. Run `dart format`, `flutter analyze`, `flutter test` (for Flutter) and lint/build/test (for web/functions) before marking a phase done.
17. Summarize changed files, exact test results, commands executed, Firebase config needed, known limitations, and next steps.
18. If a requirement is ambiguous, ask before implementing.
