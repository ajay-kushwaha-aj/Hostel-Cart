import * as admin from 'firebase-admin';

export type AdminRole =
  | 'SUPER_ADMIN'
  | 'ADMIN'
  | 'SUPPORT_AGENT'
  | 'MODERATOR'
  | 'ANALYST';

export const ALLOWED_RETAILER_HOSTS = new Set([
  'zeptonow.com',
  'www.zeptonow.com',
  'blinkit.com',
  'www.blinkit.com',
  'swiggy.com',
  'www.swiggy.com',
  'instamart.swiggy.com',
  'flipkart.com',
  'www.flipkart.com',
  'amazon.in',
  'www.amazon.in',
]);

export function assertPositiveIntegerPaise(value: unknown, fieldName: string): number {
  if (typeof value !== 'number' || !Number.isInteger(value) || value <= 0) {
    throw new Error(`${fieldName} must be a positive integer in paise.`);
  }
  return value;
}

export function isAllowedRetailerHttpsUrl(rawUrl: string): boolean {
  try {
    const parsed = new URL(rawUrl.trim());
    return (
      parsed.protocol === 'https:' &&
      ALLOWED_RETAILER_HOSTS.has(parsed.hostname.toLowerCase())
    );
  } catch {
    return false;
  }
}

/**
 * Verifies BOTH Firebase Auth custom claim (`adminRole`) AND active
 * `adminUsers/{uid}` allowlist record. Never trusts client-writable fields.
 */
export async function verifyAdminRole(
  db: admin.firestore.Firestore,
  auth: { uid: string; token: Record<string, unknown> } | undefined,
  allowedRoles: AdminRole[],
): Promise<{ uid: string; role: AdminRole }> {
  if (!auth) {
    throw new Error('UNAUTHENTICATED');
  }
  const claimRole = auth.token.adminRole as AdminRole | undefined;
  if (!claimRole || !allowedRoles.includes(claimRole)) {
    throw new Error('PERMISSION_DENIED');
  }

  const allowlistDoc = await db.collection('adminUsers').doc(auth.uid).get();
  if (!allowlistDoc.exists) {
    throw new Error('PERMISSION_DENIED');
  }

  const data = allowlistDoc.data();
  if (!data || data.active !== true || data.role !== claimRole) {
    throw new Error('PERMISSION_DENIED');
  }

  return { uid: auth.uid, role: claimRole };
}

/** Privacy-safe notification templates — never include item names, URLs, or counts. */
export const PRIVACY_SAFE_TEMPLATES = {
  contributionUpdated: 'A participant updated their contribution.',
  privacyChanged: 'A participant updated their privacy preference.',
  consentRequested:
    'The Checkout Coordinator requested access to your item list for checkout.',
  consentGranted: 'A participant granted checkout disclosure consent.',
  consentWithdrawn: 'A participant withdrew checkout disclosure consent.',
} as const;
