# HostelCart — Privacy Policy (DPDP Act 2023 Draft)

**Version:** `1.0-draft`  
**Effective Date:** `[DATE — Set prior to public launch]`  
**Data Fiduciary / Operator:** `[LEGAL NAME / BUSINESS NAME]`  
**Privacy Contact:** `privacy@YOURDOMAIN`  
**Grievance Officer:** `[GRIEVANCE OFFICER NAME]` — `grievance@YOURDOMAIN`  
**General Support:** `support@YOURDOMAIN`

> **Legal Notice:** This is a comprehensive implementation draft prepared in alignment with the **Digital Personal Data Protection Act, 2023 (DPDP Act, India)** and Google Play Data Safety guidelines. It must be reviewed and finalized by an India-qualified lawyer before public release.

---

## 1. Scope & Role of HostelCart
HostelCart (*"Shop Together. Save Together. No Unnecessary Items."*) is a collaborative group-shopping coordination tool. This Privacy Policy applies to the HostelCart Android application, public website, and related support operations.

HostelCart does **not** operate as a retailer, payment gateway, wallet, or escrow service, and does **not** process UPI PINs, OTPs, bank account numbers, or card details.

## 2. Personal Data We Collect
We follow the principle of **data minimization** and collect only what is necessary to provide the service:

| Category | Examples | Source |
|---|---|---|
| **Account & Identity** | Firebase Auth UID, display name, email address, optional profile photo | Provided by you during registration or sign-in |
| **Community Information** | Optional hostel, PG, university, or coarse delivery area label (user-entered unless separately verified) | Provided by you |
| **Group & Contribution Data** | Group title, retailer choice, planning target, split method, aggregate contribution amount (`*Paise`), order status | Created by you / group actions |
| **Private Cart Item Data** | Product name, quantity, unit price, optional retailer link, optional note | Added by you inside `privateItems/` |
| **Consent & Policy Records** | Accepted Terms/Privacy versions, coordinator disclosure consent status (`GRANTED` / `WITHDRAWN`), timestamps | Generated on consent actions |
| **Support & Grievance Data** | Ticket category, subject, description, conversation replies, optional permitted attachments | Submitted by you |
| **Device & Diagnostics** | FCM notification token (optional), crash diagnostics (scrubbed of item names/emails), basic app version | Generated automatically when enabled |

**Data We Do NOT Collect:** Aadhaar or government IDs, precise GPS location, UPI PINs, banking/card credentials, OTPs, or third-party retailer passwords.

## 3. Purpose of Processing & Legal Basis (DPDP Act 2023)
Under the DPDP Act 2023, we process your personal data based on your **free, specific, informed, unconditional, and unambiguous consent** (and legitimate operational/security needs permitted by law) for:
1. Creating and authenticating your account.
2. Coordinating group shopping sessions, invitations, and live target tracking.
3. Calculating exact integer-paise contribution totals and cost splits.
4. Enforcing **Private Cart Mode** and recording order-specific Checkout Coordinator consents.
5. Sending privacy-safe notifications about group status, consent requests, and support tickets.
6. Responding to customer support requests, complaints, abuse reports, and grievances.
7. Maintaining security, preventing fraud/abuse, and diagnosing app crashes.
8. Fulfilling applicable legal, regulatory, and audit obligations.

## 4. Private Cart Mode & Limitations
When you enable **Private Cart Mode** (`hideProductsFromParticipants: true`):
- Other group participants (including the group creator) can view **only your aggregate contribution amount**.
- Product names, quantities, item counts, product links, item-level prices, and notes remain **strictly hidden** and protected by Cloud Firestore Security Rules.
- Product details are **never** included in push notifications, public invite pages, analytics events, or unrestricted support views.
- **Important Limitation:** When an order is manually placed in a third-party retailer app (e.g., Zepto, Blinkit, Swiggy Instamart, Flipkart Minutes, Amazon Now), that retailer and delivery personnel may see the products entered into their platform.

## 5. Checkout Coordinator Disclosure Consent
A designated **Checkout Coordinator** may view your hidden product details **only** after you grant **explicit, order-specific consent** for that group order in an authorized checkout state.
- Every consent record captures the `groupId`, `ownerUid`, `coordinatorUid`, scope, policy version, and timestamp.
- You may withdraw consent before checkout proceeds; withdrawal immediately revokes access under Firestore Security Rules.

## 6. Service Providers (Data Processors) & Sharing
We do **not** sell your personal data or private shopping behavior. We share limited necessary data with trusted processors solely to operate HostelCart:
- **Google Firebase / Google Cloud** (Authentication, Cloud Firestore, Cloud Functions, Cloud Storage, Cloud Messaging, App Check, Crashlytics, Analytics).
- **Email/Uptime Providers** (only when configured for critical security/privacy complaint alerts).
- **Law Enforcement / Legal Compliance** where strictly required by applicable Indian law or valid legal order.

Cross-border storage/processing (if any region outside India is used by a processor) is disclosed and safeguarded in accordance with applicable DPDP Act rules.

## 7. Security Safeguards
- Default-deny Cloud Firestore and Storage Security Rules.
- Separation of `publicContributions/` and `privateItems/`.
- Firebase App Check, least-privilege admin custom claims + allowlist, MFA for administrators, and append-only `adminAuditLogs`.
- Encrypted transport (HTTPS/TLS).
- No security system is 100% immune; report any suspected vulnerability immediately to `privacy@YOURDOMAIN`.

## 8. Data Retention & Account Deletion
We retain data only for as long as necessary to fulfill the stated purpose or satisfy legal requirements:
- **Invite tokens:** Automatically expired and purged after a short retention period (e.g., 30 days).
- **Notifications:** Cleared after a defined retention window (e.g., 90 days).
- **Support tickets & audit logs:** Retained for documented operational/security compliance periods with restricted access.
- **Account Deletion:** You may request deletion **inside the app** (*Profile → Account Deletion Request*) or via the **public website** (`/delete-account`). Sensitive deletion requests require re-authentication. Personal profile data is deleted or anonymized subject to mandatory legal retention.

## 9. Your Rights Under the DPDP Act 2023
Subject to applicable law, as a **Data Principal** you have the right to:
1. **Access** a summary of your personal data being processed.
2. **Correct / Update** inaccurate or incomplete profile data directly in the app.
3. **Erase** your personal data (account deletion request).
4. **Withdraw Consent** at any time (with clear explanation of effects on active group orders).
5. **Grievance Redressal** through our Grievance Officer before escalating to the Data Protection Board of India.
6. **Nominate** another individual to exercise your rights in the event of death or incapacity, as prescribed under the DPDP Act.

## 10. Children & Minimum Age
HostelCart is intended for adults/university residents eligible to consent under applicable law (`[CONFIRM MINIMUM AGE — e.g., 18+ WITH LEGAL COUNSEL]`). We do not knowingly collect personal data from children without verifiable parental consent as required under Section 9 of the DPDP Act 2023.

## 11. Changes to This Policy & Grievance Contact
We may update this policy as features or legal requirements evolve. Material updates will be reflected by a new policy version and re-acknowledged in-app where required.

For questions, data rights requests, or grievances, contact:  
**Grievance Officer:** `[GRIEVANCE OFFICER NAME]` · `grievance@YOURDOMAIN`  
**Privacy Team:** `privacy@YOURDOMAIN`
