const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, updateDoc } = require('firebase/firestore');

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'hostelcart-dev',
    firestore: {
      rules: fs.readFileSync(
        path.resolve(__dirname, '../firebase/firestore.rules'),
        'utf8'
      ),
    },
  });
});

afterAll(async () => {
  if (testEnv) {
    await testEnv.cleanup();
  }
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

describe('HostelCart Firestore Rules — Default Deny & Private Cart Mode', () => {
  test('denies unauthenticated read/write to protected collections', async () => {
    const anonDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(anonDb, 'groupOrders/g1')));
    await assertFails(getDoc(doc(anonDb, 'users/u1')));
    await assertFails(getDoc(doc(anonDb, 'inviteTokens/hash1')));
    await assertFails(setDoc(doc(anonDb, 'adminUsers/u1'), { role: 'SUPER_ADMIN', active: true }));
  });

  test('denies non-member read on group order', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'groupOrders/g1'), {
        title: 'Block A',
        creatorUid: 'u1',
        status: 'OPEN',
        checkoutCoordinatorUid: 'u1',
      });
    });

    const outsiderDb = testEnv.authenticatedContext('outsider').firestore();
    await assertFails(getDoc(doc(outsiderDb, 'groupOrders/g1')));
  });

  test('enforces Private Cart Mode: participant, creator, and unconsented coordinator denied', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'groupOrders/g1'), {
        title: 'Block A',
        creatorUid: 'creator',
        status: 'READY_FOR_CHECKOUT',
        checkoutCoordinatorUid: 'coord',
      });
      await setDoc(doc(db, 'groupOrders/g1/participants/owner'), {
        uid: 'owner',
        membershipStatus: 'ACTIVE',
      });
      await setDoc(doc(db, 'groupOrders/g1/participants/creator'), {
        uid: 'creator',
        membershipStatus: 'ACTIVE',
      });
      await setDoc(doc(db, 'groupOrders/g1/participants/coord'), {
        uid: 'coord',
        membershipStatus: 'ACTIVE',
      });
      await setDoc(doc(db, 'groupOrders/g1/privateItems/item1'), {
        ownerUid: 'owner',
        productName: 'Private Item',
        quantity: 1,
        unitPricePaise: 6500,
      });
    });

    // Owner can read own private item
    const ownerDb = testEnv.authenticatedContext('owner').firestore();
    await assertSucceeds(getDoc(doc(ownerDb, 'groupOrders/g1/privateItems/item1')));

    // Creator cannot bypass privacy
    const creatorDb = testEnv.authenticatedContext('creator').firestore();
    await assertFails(getDoc(doc(creatorDb, 'groupOrders/g1/privateItems/item1')));

    // Coordinator without consent is denied
    const coordDb = testEnv.authenticatedContext('coord').firestore();
    await assertFails(getDoc(doc(coordDb, 'groupOrders/g1/privateItems/item1')));

    // Grant order-specific consent for (owner, coord) -> coordinator now allowed
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'groupOrders/g1/consents/owner_coord'), {
        groupId: 'g1',
        ownerUid: 'owner',
        coordinatorUid: 'coord',
        status: 'GRANTED',
      });
    });
    await assertSucceeds(getDoc(doc(coordDb, 'groupOrders/g1/privateItems/item1')));

    // Withdraw consent -> coordinator denied again
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(doc(ctx.firestore(), 'groupOrders/g1/consents/owner_coord'), {
        status: 'WITHDRAWN',
      });
    });
    await assertFails(getDoc(doc(coordDb, 'groupOrders/g1/privateItems/item1')));
  });

  test('denies direct client writes to groupOrders, totals, adminUsers, and audit logs', async () => {
    const userDb = testEnv.authenticatedContext('u1').firestore();
    await assertFails(setDoc(doc(userDb, 'groupOrders/g1'), { combinedSubtotalPaise: 100 }));
    await assertFails(setDoc(doc(userDb, 'adminUsers/u1'), { role: 'SUPER_ADMIN', active: true }));
    await assertFails(setDoc(doc(userDb, 'adminAuditLogs/l1'), { actionType: 'FAKE' }));
  });

  test('hides internal support messages from ticket creator', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'supportTickets/t1'), {
        createdByUid: 'u1',
        assignedToUid: 'agent1',
        status: 'IN_PROGRESS',
        priority: 'NORMAL',
      });
      await setDoc(doc(db, 'supportTickets/t1/messages/m_public'), {
        senderUid: 'agent1',
        body: 'Looking into this.',
        isInternal: false,
      });
      await setDoc(doc(db, 'supportTickets/t1/messages/m_internal'), {
        senderUid: 'agent1',
        body: 'Internal note',
        isInternal: true,
      });
    });

    const userDb = testEnv.authenticatedContext('u1').firestore();
    await assertSucceeds(getDoc(doc(userDb, 'supportTickets/t1/messages/m_public')));
    await assertFails(getDoc(doc(userDb, 'supportTickets/t1/messages/m_internal')));
  });

  test('denies routine support agent direct read of privateItems', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'adminUsers/agent1'), {
        role: 'SUPPORT_AGENT',
        active: true,
      });
      await setDoc(doc(db, 'groupOrders/g1/privateItems/item1'), {
        ownerUid: 'owner',
        productName: 'Secret',
      });
    });

    const agentDb = testEnv
      .authenticatedContext('agent1', { adminRole: 'SUPPORT_AGENT' })
      .firestore();
    await assertFails(getDoc(doc(agentDb, 'groupOrders/g1/privateItems/item1')));
  });
});
