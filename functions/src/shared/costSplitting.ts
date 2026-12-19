export type SplitMethod = 'PROPORTIONAL' | 'EQUAL' | 'CUSTOM';

export interface ShareInput {
  uid: string;
  itemSubtotalPaise: number;
  itemSpecificAdjustmentPaise?: number;
}

export interface ShareResult {
  uid: string;
  itemSubtotalPaise: number;
  allocatedSharedChargePaise: number;
  itemSpecificAdjustmentPaise: number;
  roundingRemainderPaise: number;
  totalDuePaise: number;
}

/**
 * Deterministic integer-paise cost allocation.
 * Guarantees `sum(allocatedSharedChargePaise) === sharedChargesPaise`.
 */
export function allocateCharges(
  participants: ShareInput[],
  method: SplitMethod,
  sharedChargesPaise: number,
  customSharedChargesPaise: Record<string, number> = {},
  remainderRecipientUid?: string,
): ShareResult[] {
  if (!Number.isInteger(sharedChargesPaise)) {
    throw new Error('sharedChargesPaise must be an integer.');
  }
  if (participants.length === 0) {
    if (sharedChargesPaise !== 0) {
      throw new Error('Cannot allocate charges with zero participants.');
    }
    return [];
  }

  const sorted = [...participants].sort((a, b) => a.uid.localeCompare(b.uid));
  const fallbackUid =
    remainderRecipientUid && sorted.some((p) => p.uid === remainderRecipientUid)
      ? remainderRecipientUid
      : sorted[sorted.length - 1].uid;

  if (method === 'EQUAL') {
    const base = Math.trunc(sharedChargesPaise / sorted.length);
    const remainder = sharedChargesPaise - base * sorted.length;
    return sorted.map((p) => {
      const extra = p.uid === fallbackUid ? remainder : 0;
      const itemAdj = p.itemSpecificAdjustmentPaise ?? 0;
      const total = Math.max(0, p.itemSubtotalPaise + base + extra + itemAdj);
      return {
        uid: p.uid,
        itemSubtotalPaise: p.itemSubtotalPaise,
        allocatedSharedChargePaise: base + extra,
        itemSpecificAdjustmentPaise: itemAdj,
        roundingRemainderPaise: extra,
        totalDuePaise: total,
      };
    });
  }

  if (method === 'CUSTOM') {
    const sum = sorted.reduce(
      (acc, p) => acc + (customSharedChargesPaise[p.uid] ?? 0),
      0,
    );
    if (sum !== sharedChargesPaise) {
      throw new Error(
        `Custom charges (${sum} paise) must sum exactly to shared charges (${sharedChargesPaise} paise).`,
      );
    }
    return sorted.map((p) => {
      const allocated = customSharedChargesPaise[p.uid] ?? 0;
      const itemAdj = p.itemSpecificAdjustmentPaise ?? 0;
      return {
        uid: p.uid,
        itemSubtotalPaise: p.itemSubtotalPaise,
        allocatedSharedChargePaise: allocated,
        itemSpecificAdjustmentPaise: itemAdj,
        roundingRemainderPaise: 0,
        totalDuePaise: Math.max(0, p.itemSubtotalPaise + allocated + itemAdj),
      };
    });
  }

  // PROPORTIONAL
  const totalItems = sorted.reduce((acc, p) => acc + p.itemSubtotalPaise, 0);
  if (totalItems === 0) {
    if (sharedChargesPaise !== 0) {
      throw new Error(
        'Cannot proportionally allocate charges when group subtotal is 0 paise.',
      );
    }
    return sorted.map((p) => ({
      uid: p.uid,
      itemSubtotalPaise: 0,
      allocatedSharedChargePaise: 0,
      itemSpecificAdjustmentPaise: p.itemSpecificAdjustmentPaise ?? 0,
      roundingRemainderPaise: 0,
      totalDuePaise: Math.max(0, p.itemSpecificAdjustmentPaise ?? 0),
    }));
  }

  let allocatedSum = 0;
  const baseShares: Record<string, number> = {};
  for (const p of sorted) {
    const share = Math.trunc((sharedChargesPaise * p.itemSubtotalPaise) / totalItems);
    baseShares[p.uid] = share;
    allocatedSum += share;
  }

  const remainder = sharedChargesPaise - allocatedSum;
  return sorted.map((p) => {
    const extra = p.uid === fallbackUid ? remainder : 0;
    const allocated = baseShares[p.uid] + extra;
    const itemAdj = p.itemSpecificAdjustmentPaise ?? 0;
    return {
      uid: p.uid,
      itemSubtotalPaise: p.itemSubtotalPaise,
      allocatedSharedChargePaise: allocated,
      itemSpecificAdjustmentPaise: itemAdj,
      roundingRemainderPaise: extra,
      totalDuePaise: Math.max(0, p.itemSubtotalPaise + allocated + itemAdj),
    };
  });
}
