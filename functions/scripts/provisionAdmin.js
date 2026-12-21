/**
 * Trusted local CLI script to provision an initial HostelCart admin user.
 *
 * Usage (requires local service-account credentials NOT committed to Git):
 *   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\service-account.json"
 *   node functions/scripts/provisionAdmin.js <UID> <EMAIL> <SUPER_ADMIN|ADMIN|SUPPORT_AGENT|MODERATOR|ANALYST>
 *
 * Assigns BOTH:
 *   1. Firebase Auth custom claim: { adminRole: role }
 *   2. Active allowlist document: adminUsers/{uid}
 * And writes an append-only adminAuditLogs entry.
 */

const admin = require('firebase-admin');

const VALID_ROLES = new Set([
  'SUPER_ADMIN',
  'ADMIN',
  'SUPPORT_AGENT',
  'MODERATOR',
  'ANALYST',
]);

async function main() {
  const [, , uid, email, role] = process.argv;

  if (!uid || !email || !role || !VALID_ROLES.has(role)) {
    console.error(
      'Usage: node functions/scripts/provisionAdmin.js <UID> <EMAIL> <ROLE>',
    );
    console.error(`Valid roles: ${Array.from(VALID_ROLES).join(', ')}`);
    process.exit(1);
  }

  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    console.error(
      'ERROR: Set GOOGLE_APPLICATION_CREDENTIALS to a local service-account JSON file outside this repo.',
    );
    process.exit(1);
  }

  admin.initializeApp();
  const auth = admin.auth();
  const db = admin.firestore();

  await auth.setCustomUserClaims(uid, { adminRole: role });

  await db.collection('adminUsers').doc(uid).set(
    {
      uid,
      email,
      role,
      active: true,
      mfaRequired: true,
      provisionedByUid: 'CLI_BOOTSTRAP',
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  await db.collection('adminAuditLogs').add({
    actorUid: 'CLI_BOOTSTRAP',
    actorRole: 'SUPER_ADMIN',
    actionType: 'ADMIN_ROLE_PROVISIONED',
    targetResourceType: 'adminUsers',
    targetResourceId: uid,
    result: 'SUCCESS',
    reason: `Provisioned role ${role} via trusted Admin SDK script`,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log(`Provisioned ${role} for ${email} (${uid}).`);
  console.log('Remember to enforce MFA on this account before production use.');
}

main().catch((err) => {
  console.error('Failed to provision admin:', err);
  process.exit(1);
});
