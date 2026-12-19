# HostelCart — Cloud Firestore Database Schema

**Version:** 1.0  
**Status:** Phase 0 Baseline  
**Currency Standard:** **Integer paise** (`*Paise`) everywhere — never floating-point rupees.  
**Timestamps:** Server timestamps (`FieldValue.serverTimestamp()`) on all writes.  
**Schema Versioning:** Every core document includes `schemaVersion: 1`.

---

## 1. Collection Hierarchy

```text
users/{uid}
communities/{communityId}
groupOrders/{groupId}
  ├── participants/{uid}
  ├── publicContributions/{uid}
  ├── privateItems/{itemId}
  ├── events/{eventId}
  ├── consents/{consentId}
  ├── paymentRecords/{recordId}
  └── reconciliations/{reconciliationId}
inviteTokens/{tokenHash}
notifications/{notificationId}
supportTickets/{ticketId}
  ├── messages/{messageId}
  └── auditEvents/{eventId}
reports/{reportId}
platformConfigs/{platformId}
adminUsers/{uid}
adminAuditLogs/{logId}
legalDocuments/{documentVersion}
idempotencyKeys/{keyId}                 # Server-only internal collection
rateLimits/{bucketId}                   # Server-only internal collection
```

---

## 2. Collection Specifications

### 2.1 `users/{uid}`
| Field | Type | Notes |
|---|---|---|
| `uid` | `string` | Firebase Auth UID (matches doc ID) |
| `displayName` | `string` | Required, user-editable |
| `email` | `string \| null` | From Auth provider |
| `photoUrl` | `string \| null` | Optional |
| `communityId` | `string \| null` | Optional reference to `communities/{id}` |
| `communityLabel` | `string \| null` | User-entered hostel/PG/area label (unverified unless flagged) |
| `accountStatus` | `string` | `ACTIVE` \| `SUSPENDED` \| `DELETION_PENDING` \| `DELETED` |
| `acceptedTermsVersion` | `string` | Required before app use |
| `acceptedPrivacyVersion` | `string` | Required before app use |
| `policyAcceptedAt` | `timestamp` | Server timestamp |
| `notificationPrefs` | `map` | `{ groupUpdates, paymentUpdates, supportUpdates, nonEssential }` |
| `fcmTokens` | `array<string>` | Managed securely; purged on logout/invalid token |
| `createdAt` / `updatedAt` | `timestamp` | Server timestamps |

### 2.2 `communities/{communityId}`
| Field | Type | Notes |
|---|---|---|
| `name` | `string` | Display name |
| `type` | `string` | `UNIVERSITY` \| `HOSTEL` \| `PG` \| `LOCAL_AREA` \| `OTHER` |
| `areaLabel` | `string` | Coarse neighborhood/campus label (no precise GPS) |
| `isVerified` | `boolean` | Only set by authorized admin (never imply official university endorsement) |
| `status` | `string` | `ACTIVE` \| `DISABLED` |
| `memberCount` | `number` | Aggregate server-maintained counter |
| `createdAt` / `updatedAt` | `timestamp` | Server timestamps |

### 2.3 `groupOrders/{groupId}`
```json
{
  "title": "Hostel Block A essentials",
  "creatorUid": "AUTH_UID",
  "platformId": "blinkit",
  "communityId": "COMMUNITY_ID",
  "areaLabel": "Block A Gate",
  "currency": "INR",
  "targetAmountPaise": 19900,
  "combinedSubtotalPaise": 21500,
  "sharedChargesPaise": 3000,
  "status": "OPEN",
  "splitMethod": "PROPORTIONAL",
  "checkoutCoordinatorUid": null,
  "participantCount": 4,
  "participantLimit": 15,
  "lockedSnapshot": null,
  "orderReference": null,
  "createdAt": "SERVER_TIMESTAMP",
  "updatedAt": "SERVER_TIMESTAMP",
  "expiresAt": "TIMESTAMP",
  "lockedAt": null,
  "placedAt": null,
  "completedAt": null,
  "schemaVersion": 1
}
```
Supported `platformId` values: `zepto`, `blinkit`, `instamart`, `flipkart_minutes`, `amazon_now`, `other`.  
Supported `splitMethod` values: `PROPORTIONAL`, `EQUAL`, `CUSTOM`.

### 2.4 `groupOrders/{groupId}/participants/{uid}` (Membership & Role)
```json
{
  "uid": "AUTH_UID",
  "displayName": "Ajay",
  "role": "PARTICIPANT",
  "hideProductsFromParticipants": true,
  "contributionAmountPaise": 12000,
  "membershipStatus": "ACTIVE",
  "joinedAt": "SERVER_TIMESTAMP",
  "updatedAt": "SERVER_TIMESTAMP"
}
```
Roles: `CREATOR` | `COORDINATOR` | `PARTICIPANT`.  
Statuses: `ACTIVE` | `LEFT` | `REMOVED`.  
**No product names, quantities, item counts, links, or notes allowed here.**

### 2.5 `groupOrders/{groupId}/publicContributions/{uid}` (Public-Safe Aggregate)
```json
{
  "uid": "AUTH_UID",
  "displayName": "Ajay",
  "hideProductsFromParticipants": true,
  "subtotalPaise": 12000,
  "allocatedChargePaise": 1500,
  "itemSpecificAdjustmentPaise": 0,
  "totalDuePaise": 13500,
  "updatedAt": "SERVER_TIMESTAMP"
}
```
Explicitly separates public contribution totals from private item documents. **Must never include item count, names, quantities, URLs, or notes.**

### 2.6 `groupOrders/{groupId}/privateItems/{itemId}` (STRICTLY PRIVATE)
```json
{
  "ownerUid": "AUTH_UID",
  "productName": "Milk 500 ml",
  "quantity": 1,
  "unitPricePaise": 6500,
  "subtotalPaise": 6500,
  "productUrl": null,
  "note": null,
  "itemStatus": "ACTIVE",
  "version": 1,
  "createdAt": "SERVER_TIMESTAMP",
  "updatedAt": "SERVER_TIMESTAMP"
}
```
- `itemStatus`: `ACTIVE` | `REMOVED` | `UNAVAILABLE`.
- Readable **only** by `ownerUid`, OR by the group's `checkoutCoordinatorUid` if a `GRANTED`, order-specific consent exists in `consents/` and the group is in an authorized checkout state (`AWAITING_CONSENTS`, `READY_FOR_CHECKOUT`, `CHECKOUT_IN_PROGRESS`, `PLACED`, `RECONCILIATION_REQUIRED`).
- Creator, other participants, and routine admins are **denied** reads.

### 2.7 `groupOrders/{groupId}/consents/{consentId}`
```json
{
  "groupId": "GROUP_ID",
  "ownerUid": "PARTICIPANT_UID",
  "coordinatorUid": "COORDINATOR_UID",
  "scope": "CHECKOUT_ITEM_DETAILS",
  "policyVersion": "1.0",
  "status": "GRANTED",
  "requestedAt": "SERVER_TIMESTAMP",
  "respondedAt": "SERVER_TIMESTAMP",
  "withdrawnAt": null
}
```
Document ID convention for deterministic Security Rule lookups: `{ownerUid}_{coordinatorUid}`.  
Statuses: `PENDING` | `GRANTED` | `DECLINED` | `WITHDRAWN` | `EXPIRED`.

### 2.8 `groupOrders/{groupId}/events/{eventId}`
Privacy-safe append-only order activity log.
- `type`: `GROUP_CREATED`, `PARTICIPANT_JOINED`, `CONTRIBUTION_UPDATED`, `PRIVACY_CHANGED`, `TARGET_REACHED`, `GROUP_LOCKED`, `CONSENT_REQUESTED`, `CONSENT_GRANTED`, `CONSENT_WITHDRAWN`, `CHECKOUT_STARTED`, `ORDER_PLACED`, `RECONCILIATION_UPDATED`, `ORDER_COMPLETED`, `ORDER_CANCELLED`.
- `actorUid`, `summary` (generic text — **never** product names/URLs/notes), `createdAt`.

### 2.9 `groupOrders/{groupId}/paymentRecords/{recordId}`
- `uid`, `amountPaise`, `status` (`PENDING` | `PAID_REPORTED` | `ACKNOWLEDGED` | `DISPUTED` | `WAIVED`), `method` (`UPI_EXTERNAL` | `CASH` | `OTHER`), `note` (no PIN/OTP/bank details), `reportedByUid`, `acknowledgedByUid`, `createdAt`, `updatedAt`.

### 2.10 `groupOrders/{groupId}/reconciliations/{reconciliationId}`
- `originalSubtotalPaise`, `actualItemTotalPaise`, `chargesBreakdown` (`deliveryPaise`, `handlingPaise`, `platformFeePaise`, `smallCartFeePaise`, `taxPaise`, `discountPaise`, `otherSharedPaise`), `itemSpecificAdjustments`, `finalPayablePaise`, `participantShares` (`[{ uid, subtotalPaise, sharedChargePaise, itemAdjustmentPaise, totalDuePaise, acknowledged }]`), `orderReference` (non-sensitive), `recordedByUid`, `createdAt`, `updatedAt`.

### 2.11 `inviteTokens/{tokenHash}`
- Doc ID is SHA-256 hash of a high-entropy random invite token (raw token never stored).
- Fields: `groupId`, `platformId`, `publicTitle`, `targetAmountPaise`, `status` (`ACTIVE` | `REVOKED` | `EXPIRED`), `createdByUid`, `maxUses`, `usedCount`, `expiresAt`, `createdAt`.
- **Client reads denied** — resolved solely via rate-limited Cloud Function (`resolveInvitePreview`, `joinGroup`).

### 2.12 `notifications/{notificationId}`
- `recipientUid`, `type`, `title`, `body` (privacy-safe), `relatedGroupId`, `relatedTicketId`, `read`, `createdAt`.

### 2.13 `supportTickets/{ticketId}`
- `ticketNumber` (human-readable), `createdByUid`, `category`, `subject`, `description`, `relatedGroupId`, `attachments` (`[{ path, contentType, sizeBytes }]`), `priority` (`LOW` | `NORMAL` | `HIGH` | `CRITICAL`), `status` (`OPEN` | `IN_PROGRESS` | `WAITING_FOR_USER` | `RESOLVED` | `CLOSED`), `assignedToUid`, `createdAt`, `updatedAt`, `resolvedAt`, `closedAt`.
- Subcollection `messages/{messageId}`: `senderUid`, `senderRole`, `body`, `isInternal` (internal notes never readable by ticket creator), `createdAt`.
- Subcollection `auditEvents/{eventId}`: immutable status/assignment/escalation trail.

### 2.14 `reports/{reportId}`
- `reporterUid`, `targetType` (`USER` | `GROUP` | `COMMUNITY`), `targetId`, `reason`, `details`, `status` (`OPEN` | `UNDER_REVIEW` | `ACTION_TAKEN` | `DISMISSED`), `assignedToUid`, `resolutionNote`, `createdAt`, `updatedAt`.

### 2.15 `platformConfigs/{platformId}`
- `enabled`, `displayName`, `iconKey`, `suggestedTargetPaise`, `expiryDefaultMinutes`, `maxParticipants`, `featureFlags`, `maintenanceMode`, `supportSlaText`, `updatedByUid`, `updatedAt`.

### 2.16 `adminUsers/{uid}`
- `uid`, `email`, `role` (`SUPER_ADMIN` | `ADMIN` | `SUPPORT_AGENT` | `MODERATOR` | `ANALYST`), `active`, `mfaRequired`, `provisionedByUid`, `createdAt`, `updatedAt`.

### 2.17 `adminAuditLogs/{logId}` (Append-Only)
- `eventId`, `actorUid`, `actorRole`, `actionType`, `targetResourceType`, `targetResourceId`, `result` (`SUCCESS` | `DENIED` | `FAILED`), `reason`, `metadata` (scrubbed — no secrets/passwords/tokens/OTPs), `createdAt`.

### 2.18 `legalDocuments/{documentVersion}`
- `type` (`PRIVACY_POLICY` | `TERMS` | `REFUND_INFO`), `version`, `title`, `contentMarkdown`, `contentHash`, `effectiveDate`, `status` (`DRAFT` | `PUBLISHED` | `ARCHIVED`), `publishedByUid`, `publishedAt`.

---

## 3. Order Lifecycle State Machine

```mermaid
stateDiagram-v2
  [*] --> DRAFT
  DRAFT --> OPEN
  OPEN --> TARGET_REACHED: combinedSubtotal >= target
  TARGET_REACHED --> OPEN: item removed below target
  OPEN --> LOCKED: creator/authorized lock
  TARGET_REACHED --> LOCKED: creator/authorized lock
  LOCKED --> AWAITING_CONSENTS: private items exist
  LOCKED --> READY_FOR_CHECKOUT: no private items pending consent
  AWAITING_CONSENTS --> READY_FOR_CHECKOUT: required consents granted
  READY_FOR_CHECKOUT --> CHECKOUT_IN_PROGRESS
  CHECKOUT_IN_PROGRESS --> PLACED: order ref recorded
  PLACED --> RECONCILIATION_REQUIRED: bill differs from estimate
  PLACED --> COMPLETED: final bill acknowledged
  RECONCILIATION_REQUIRED --> COMPLETED: reconciliation complete

  OPEN --> CANCELLED
  TARGET_REACHED --> CANCELLED
  LOCKED --> CANCELLED
  AWAITING_CONSENTS --> CANCELLED
  READY_FOR_CHECKOUT --> CANCELLED
  OPEN --> EXPIRED: scheduled expiry
  TARGET_REACHED --> EXPIRED: scheduled expiry
  CHECKOUT_IN_PROGRESS --> FAILED
```

---

## 4. Planned Composite Indexes

1. `groupOrders`: `(communityId ASC, status ASC, createdAt DESC)`
2. `groupOrders`: `(creatorUid ASC, createdAt DESC)`
3. `groupOrders`: `(status ASC, expiresAt ASC)` (for scheduled expiry job)
4. `notifications`: `(recipientUid ASC, createdAt DESC)`
5. `supportTickets`: `(createdByUid ASC, createdAt DESC)`
6. `supportTickets`: `(status ASC, priority DESC, createdAt DESC)`
7. `supportTickets`: `(assignedToUid ASC, status ASC, updatedAt DESC)`
8. `reports`: `(status ASC, createdAt DESC)`
9. `adminAuditLogs`: `(actorUid ASC, createdAt DESC)`
10. `adminAuditLogs`: `(actionType ASC, createdAt DESC)`
