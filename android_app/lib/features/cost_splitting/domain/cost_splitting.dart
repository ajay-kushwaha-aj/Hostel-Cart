import '../../group_orders/domain/group_order_models.dart';

class ChargeBreakdown {
  const ChargeBreakdown({
    this.deliveryPaise = 0,
    this.handlingPaise = 0,
    this.platformFeePaise = 0,
    this.smallCartFeePaise = 0,
    this.taxPaise = 0,
    this.otherSharedPaise = 0,
    this.discountPaise = 0,
  });

  final int deliveryPaise;
  final int handlingPaise;
  final int platformFeePaise;
  final int smallCartFeePaise;
  final int taxPaise;
  final int otherSharedPaise;
  final int discountPaise;

  /// Net shared charges in integer paise (discounts reduce the total).
  int get netSharedPaise =>
      deliveryPaise +
      handlingPaise +
      platformFeePaise +
      smallCartFeePaise +
      taxPaise +
      otherSharedPaise -
      discountPaise;
}

class ParticipantShareInput {
  const ParticipantShareInput({
    required this.uid,
    required this.displayName,
    required this.itemSubtotalPaise,
    this.itemSpecificAdjustmentPaise = 0,
  });

  final String uid;
  final String displayName;
  final int itemSubtotalPaise;
  final int itemSpecificAdjustmentPaise;
}

class ParticipantShareResult {
  const ParticipantShareResult({
    required this.uid,
    required this.displayName,
    required this.itemSubtotalPaise,
    required this.allocatedSharedChargePaise,
    required this.itemSpecificAdjustmentPaise,
    required this.roundingRemainderPaise,
  });

  final String uid;
  final String displayName;
  final int itemSubtotalPaise;
  final int allocatedSharedChargePaise;
  final int itemSpecificAdjustmentPaise;
  final int roundingRemainderPaise;

  int get totalDuePaise {
    final total =
        itemSubtotalPaise +
        allocatedSharedChargePaise +
        itemSpecificAdjustmentPaise;
    return total < 0 ? 0 : total;
  }
}

/// Deterministic integer-paise cost allocation engine.
/// Guarantees `sum(allocatedSharedChargePaise) == sharedChargesPaise`.
abstract final class CostSplitter {
  static List<ParticipantShareResult> allocate({
    required List<ParticipantShareInput> participants,
    required SplitMethod method,
    required int sharedChargesPaise,
    Map<String, int>? customSharedChargesPaise,
    String? remainderRecipientUid,
  }) {
    if (participants.isEmpty) {
      if (sharedChargesPaise != 0) {
        throw StateError('Cannot allocate charges with zero participants.');
      }
      return const [];
    }

    // Deterministic ordering by UID so remainder allocation is reproducible.
    final sorted = [...participants]..sort((a, b) => a.uid.compareTo(b.uid));
    final fallbackUid =
        (remainderRecipientUid != null &&
            sorted.any((p) => p.uid == remainderRecipientUid))
        ? remainderRecipientUid
        : sorted.last.uid;

    switch (method) {
      case SplitMethod.equal:
        return _allocateEqual(sorted, sharedChargesPaise, fallbackUid);
      case SplitMethod.proportional:
        return _allocateProportional(sorted, sharedChargesPaise, fallbackUid);
      case SplitMethod.custom:
        return _allocateCustom(
          sorted,
          sharedChargesPaise,
          customSharedChargesPaise ?? const {},
        );
    }
  }

  static List<ParticipantShareResult> _allocateEqual(
    List<ParticipantShareInput> sorted,
    int sharedChargesPaise,
    String remainderUid,
  ) {
    final count = sorted.length;
    final baseShare = sharedChargesPaise ~/ count;
    final remainder = sharedChargesPaise - (baseShare * count);

    return sorted.map((p) {
      final extra = p.uid == remainderUid ? remainder : 0;
      return ParticipantShareResult(
        uid: p.uid,
        displayName: p.displayName,
        itemSubtotalPaise: p.itemSubtotalPaise,
        allocatedSharedChargePaise: baseShare + extra,
        itemSpecificAdjustmentPaise: p.itemSpecificAdjustmentPaise,
        roundingRemainderPaise: extra,
      );
    }).toList();
  }

  static List<ParticipantShareResult> _allocateProportional(
    List<ParticipantShareInput> sorted,
    int sharedChargesPaise,
    String remainderUid,
  ) {
    final totalItems = sorted.fold<int>(
      0,
      (sum, p) => sum + p.itemSubtotalPaise,
    );

    if (totalItems == 0) {
      if (sharedChargesPaise != 0) {
        throw StateError(
          'Cannot proportionally allocate charges when group subtotal is ₹0. Use Equal or Custom split.',
        );
      }
      return sorted
          .map(
            (p) => ParticipantShareResult(
              uid: p.uid,
              displayName: p.displayName,
              itemSubtotalPaise: 0,
              allocatedSharedChargePaise: 0,
              itemSpecificAdjustmentPaise: p.itemSpecificAdjustmentPaise,
              roundingRemainderPaise: 0,
            ),
          )
          .toList();
    }

    // Integer floor division using truncation toward zero; remainder applied deterministically.
    final baseShares = <String, int>{};
    var allocatedSum = 0;
    for (final p in sorted) {
      final share = (sharedChargesPaise * p.itemSubtotalPaise) ~/ totalItems;
      baseShares[p.uid] = share;
      allocatedSum += share;
    }

    final remainder = sharedChargesPaise - allocatedSum;

    return sorted.map((p) {
      final extra = p.uid == remainderUid ? remainder : 0;
      return ParticipantShareResult(
        uid: p.uid,
        displayName: p.displayName,
        itemSubtotalPaise: p.itemSubtotalPaise,
        allocatedSharedChargePaise: baseShares[p.uid]! + extra,
        itemSpecificAdjustmentPaise: p.itemSpecificAdjustmentPaise,
        roundingRemainderPaise: extra,
      );
    }).toList();
  }

  static List<ParticipantShareResult> _allocateCustom(
    List<ParticipantShareInput> sorted,
    int sharedChargesPaise,
    Map<String, int> customCharges,
  ) {
    var customSum = 0;
    for (final p in sorted) {
      customSum += customCharges[p.uid] ?? 0;
    }
    if (customSum != sharedChargesPaise) {
      throw ArgumentError(
        'Custom charges ($customSum paise) must sum exactly to shared charges ($sharedChargesPaise paise).',
      );
    }

    return sorted.map((p) {
      return ParticipantShareResult(
        uid: p.uid,
        displayName: p.displayName,
        itemSubtotalPaise: p.itemSubtotalPaise,
        allocatedSharedChargePaise: customCharges[p.uid] ?? 0,
        itemSpecificAdjustmentPaise: p.itemSpecificAdjustmentPaise,
        roundingRemainderPaise: 0,
      );
    }).toList();
  }
}

/// Validates server-equivalent lock & lifecycle state transitions.
abstract final class GroupLockService {
  static const Map<GroupStatus, Set<GroupStatus>> _allowedTransitions = {
    GroupStatus.draft: {GroupStatus.open, GroupStatus.cancelled},
    GroupStatus.open: {
      GroupStatus.targetReached,
      GroupStatus.locked,
      GroupStatus.cancelled,
      GroupStatus.expired,
    },
    GroupStatus.targetReached: {
      GroupStatus.open,
      GroupStatus.locked,
      GroupStatus.cancelled,
      GroupStatus.expired,
    },
    GroupStatus.locked: {
      GroupStatus.open,
      GroupStatus.targetReached,
      GroupStatus.awaitingConsents,
      GroupStatus.readyForCheckout,
      GroupStatus.cancelled,
    },
    GroupStatus.awaitingConsents: {
      GroupStatus.readyForCheckout,
      GroupStatus.locked,
      GroupStatus.cancelled,
    },
    GroupStatus.readyForCheckout: {
      GroupStatus.checkoutInProgress,
      GroupStatus.awaitingConsents,
      GroupStatus.cancelled,
    },
    GroupStatus.checkoutInProgress: {
      GroupStatus.placed,
      GroupStatus.failed,
      GroupStatus.cancelled,
    },
    GroupStatus.placed: {
      GroupStatus.reconciliationRequired,
      GroupStatus.completed,
    },
    GroupStatus.reconciliationRequired: {GroupStatus.completed},
    GroupStatus.completed: {},
    GroupStatus.cancelled: {},
    GroupStatus.expired: {},
    GroupStatus.failed: {},
  };

  static bool canTransition(GroupStatus from, GroupStatus to) {
    return _allowedTransitions[from]?.contains(to) ?? false;
  }

  /// Idempotent lock operation: creator or assigned coordinator only.
  static GroupOrder lock({
    required GroupOrder group,
    required String actorUid,
  }) {
    final authorized =
        actorUid == group.creatorUid ||
        (group.checkoutCoordinatorUid != null &&
            actorUid == group.checkoutCoordinatorUid);
    if (!authorized) {
      throw StateError(
        'Only the group creator or assigned coordinator can lock this group.',
      );
    }

    // Idempotent: locking an already locked group returns it unchanged.
    if (group.status == GroupStatus.locked) {
      return group;
    }

    if (!canTransition(group.status, GroupStatus.locked)) {
      throw StateError('Cannot lock a group in ${group.status.label} state.');
    }

    return group.copyWith(status: GroupStatus.locked);
  }

  static GroupOrder unlock({
    required GroupOrder group,
    required String actorUid,
  }) {
    if (actorUid != group.creatorUid) {
      throw StateError('Only the group creator can unlock this group.');
    }
    if (group.status != GroupStatus.locked) {
      throw StateError('Only a locked group can be unlocked.');
    }

    final restored = group.isTargetReached
        ? GroupStatus.targetReached
        : GroupStatus.open;
    return group.copyWith(status: restored);
  }
}
