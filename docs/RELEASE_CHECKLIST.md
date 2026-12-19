# HostelCart — Release, Security & Pilot Readiness Checklist (Phases 11 & 12)

**Status:** Pre-Pilot Verification Complete — **No Production Deployment Performed**

---

## 1. Automated Verification Summary

| Surface | Checks | Status |
|---|---|---|
| **Flutter Android App (`android_app/`)** | `dart format`, `flutter analyze`, `flutter test` | Verified (0 analyzer issues, 37/37 tests passing) |
| **Public Website (`public_website/`)** | `tsc && vite build` | Passing |
| **Admin Dashboard (`admin_dashboard/`)** | `tsc && vite build` | Passing |
| **Firestore Security Rules (`tests/`)** | Emulator negative test suite authored (`tests/firestore.rules.test.js`) | Pending live execution (requires `firebase-tools` install) |

---

## 2. Mandatory Pilot Gate (Do Not Skip)

1. Install Firebase CLI & FlutterFire CLI:
   ```powershell
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Run the Firestore Rules Emulator test suite and verify **100% pass**:
   ```powershell
   cd tests; npm install
   cd ..\firebase; firebase emulators:exec --only firestore "npm --prefix ../tests run test:rules"
   ```
3. Run manual multi-device Android testing across **at least 5 Android devices** covering:
   - Account sign-up, login, email verification, and policy version acceptance
   - Create Group → Invite Share/Join → Add/Edit/Remove own items
   - **Private Cart Mode** (verify peers, creator, and unconsented coordinator cannot view hidden items)
   - Coordinator consent grant/withdraw
   - Charge splitting (Equal / Proportional / Custom) summing exactly to Final Bill
   - Support ticket creation & internal note isolation
4. Review and remediate the 4 `npm audit` advisories reported on Vite 5 dev dependencies in `public_website/` and `admin_dashboard/`.

---

## 3. Firebase & Production Configuration Checklist

- [ ] Create isolated projects: `hostelcart-dev`, `hostelcart-staging`, `hostelcart-prod`.
- [ ] Enable Firestore in selected region (`asia-south1` Mumbai recommended for India latency).
- [ ] Configure Google Cloud **budget alerts** on every project (Blaze plan required for Cloud Functions & scheduled jobs).
- [ ] Run `flutterfire configure` inside `android_app/` for each environment (`google-services.json` remains gitignored).
- [ ] Deploy default-deny `firebase/firestore.rules`, `firebase/storage.rules`, and `firebase/firestore.indexes.json` **only after** Emulator tests pass.
- [ ] Start **Firebase App Check** in monitor mode, verify real-device traffic, then switch to **Enforce**.
- [ ] Provision initial `SUPER_ADMIN` custom claim & `adminUsers/{uid}` document via a trusted Admin SDK script (never a client-writable field).
- [ ] Enable MFA for all administrator accounts.
- [ ] Configure Crashlytics & privacy-scrubbed Analytics events.
- [ ] Configure optional external email provider (critical ticket alerts) and uptime monitor (`/health`) — until configured, the Admin Dashboard must continue displaying `"Monitoring integration not configured"`.

---

## 4. Legal, Domain & Play Console Checklist (Phase 12)

- [ ] Complete India-qualified legal review of Privacy Policy (DPDP Act), Terms & Conditions, and Cancellation/Refund Information.
- [ ] Replace `YOURDOMAIN` email placeholders (`support@`, `privacy@`, `grievance@`) with business-controlled inboxes.
- [ ] Host `public_website/public/.well-known/assetlinks.json` with production Android signing key SHA-256 fingerprint for Verified App Links.
- [ ] Verify both **in-app** and **web** (`/delete-account`) account deletion flows end to end.
- [ ] Generate signed Android App Bundle (AAB):
  ```powershell
  cd android_app
  flutter build appbundle --release --dart-define=APP_ENV=prod --dart-define=USE_EMULATORS=false
  ```
- [ ] Complete Google Play Console listing, Privacy Policy URL, and **Data Safety** form accurately.
- [ ] Release to Internal Testing → Closed Pilot → Gradual Production Rollout.
- [ ] Document backup/restore & incident response runbook.

---

## 5. Known Limitations at Phase 11 Exit

- Live Firebase Cloud Functions deployment, FCM push delivery, and real Cloud Monitoring metrics require provisioned Firebase Blaze projects and credentials (not present in this local repo).
- `tests/firestore.rules.test.js` requires global `firebase-tools` to execute locally.
- Legacy root React prototype (`src/`) remains untouched pending your decision to archive or remove it.
