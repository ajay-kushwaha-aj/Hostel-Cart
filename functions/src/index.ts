import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onDocumentWritten } from 'firebase-functions/v2/firestore';

admin.initializeApp();
const db = admin.firestore();

/**
 * Legacy helper: Validates hostel invite code and joins user to the hostel.
 */
export const joinHostelWithCode = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      'unauthenticated',
      'User must be authenticated to join a hostel.',
    );
  }

  const inviteCode = request.data?.inviteCode;
  if (!inviteCode || typeof inviteCode !== 'string') {
    throw new HttpsError('invalid-argument', 'Valid invite code required.');
  }

  const cleanCode = inviteCode.trim().toUpperCase();

  if (cleanCode === 'HOSTEL2026') {
    const userId = request.auth.uid;
    const hostelId = 'HOSTEL_PILOT_01';

    await db.collection('users').doc(userId).set(
      {
        hostelId,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    return {
      success: true,
      hostelId,
      message: 'Joined Pilot Boys Hostel successfully!',
    };
  }

  throw new HttpsError('not-found', 'Invalid hostel invite code.');
});

/**
 * Recalculates group subtotal and derived state on item writes (integer paise).
 */
export const onOrderItemWritten = onDocumentWritten(
  'orders/{orderId}/items/{itemId}',
  async (event) => {
    const orderId = event.params.orderId;
    const orderRef = db.collection('orders').doc(orderId);

    return db.runTransaction(async (transaction) => {
      const orderDoc = await transaction.get(orderRef);
      if (!orderDoc.exists) {
        return;
      }

      const orderData = orderDoc.data()!;
      if (['COMPLETED', 'CANCELLED', 'EXPIRED'].includes(orderData.status)) {
        return;
      }

      const itemsSnapshot = await transaction.get(
        orderRef.collection('items').where('isActive', '==', true),
      );

      let groupSubtotalPaise = 0;
      itemsSnapshot.forEach((doc) => {
        const item = doc.data();
        if (!item.isUnavailable && typeof item.subtotalPaise === 'number') {
          groupSubtotalPaise += item.subtotalPaise;
        }
      });

      const minimumAmountPaise = orderData.minimumAmountPaise || 0;
      let newStatus = orderData.status;

      if (orderData.status === 'OPEN' || orderData.status === 'THRESHOLD_REACHED') {
        newStatus =
          groupSubtotalPaise >= minimumAmountPaise
            ? 'THRESHOLD_REACHED'
            : 'OPEN';
      }

      transaction.update(orderRef, {
        groupItemSubtotalPaise: groupSubtotalPaise,
        status: newStatus,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });
  },
);

export { healthCheck } from './health/healthCheck';
export { allocateCharges } from './shared/costSplitting';
export {
  ALLOWED_RETAILER_HOSTS,
  PRIVACY_SAFE_TEMPLATES,
  assertPositiveIntegerPaise,
  isAllowedRetailerHttpsUrl,
  verifyAdminRole,
} from './shared/validation';
