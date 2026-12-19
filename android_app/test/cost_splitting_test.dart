import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/cost_splitting/domain/cost_splitting.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';

void main() {
  final participants = const [
    ParticipantShareInput(
      uid: 'u1',
      displayName: 'Ajay',
      itemSubtotalPaise: 5400,
    ),
    ParticipantShareInput(
      uid: 'u2',
      displayName: 'Rohan',
      itemSubtotalPaise: 4500,
    ),
    ParticipantShareInput(
      uid: 'u3',
      displayName: 'Sneha',
      itemSubtotalPaise: 4600,
    ),
  ];

  group('CostSplitter (Integer Paise Exactness)', () {
    test('equal split allocates rounding remainder deterministically', () {
      final result = CostSplitter.allocate(
        participants: participants,
        method: SplitMethod.equal,
        sharedChargesPaise: 1000, // ₹10 split 3 ways -> 333 + 333 + 334
        remainderRecipientUid: 'u1',
      );

      final sum = result.fold<int>(
        0,
        (acc, r) => acc + r.allocatedSharedChargePaise,
      );
      expect(sum, 1000);
      expect(
        result.firstWhere((r) => r.uid == 'u1').allocatedSharedChargePaise,
        334,
      );
      expect(
        result.firstWhere((r) => r.uid == 'u2').allocatedSharedChargePaise,
        333,
      );
    });

    test(
      'proportional split sums exactly to shared charges with discounts',
      () {
        final breakdown = const ChargeBreakdown(
          deliveryPaise: 2500,
          platformFeePaise: 500,
          discountPaise: 1000,
        );
        expect(breakdown.netSharedPaise, 2000);

        final result = CostSplitter.allocate(
          participants: participants,
          method: SplitMethod.proportional,
          sharedChargesPaise: breakdown.netSharedPaise,
          remainderRecipientUid: 'u1',
        );

        final chargeSum = result.fold<int>(
          0,
          (acc, r) => acc + r.allocatedSharedChargePaise,
        );
        final totalDueSum = result.fold<int>(
          0,
          (acc, r) => acc + r.totalDuePaise,
        );

        expect(chargeSum, 2000);
        expect(totalDueSum, 5400 + 4500 + 4600 + 2000);
      },
    );

    test('proportional split rejects zero subtotal with non-zero charges', () {
      expect(
        () => CostSplitter.allocate(
          participants: const [
            ParticipantShareInput(
              uid: 'u1',
              displayName: 'Ajay',
              itemSubtotalPaise: 0,
            ),
          ],
          method: SplitMethod.proportional,
          sharedChargesPaise: 1500,
        ),
        throwsStateError,
      );
    });

    test('custom split requires exact sum match', () {
      expect(
        () => CostSplitter.allocate(
          participants: participants,
          method: SplitMethod.custom,
          sharedChargesPaise: 1000,
          customSharedChargesPaise: {'u1': 500, 'u2': 400, 'u3': 0},
        ),
        throwsArgumentError,
      );

      final ok = CostSplitter.allocate(
        participants: participants,
        method: SplitMethod.custom,
        sharedChargesPaise: 1000,
        customSharedChargesPaise: {'u1': 500, 'u2': 300, 'u3': 200},
      );
      expect(
        ok.fold<int>(0, (acc, r) => acc + r.allocatedSharedChargePaise),
        1000,
      );
    });
  });

  group('GroupLockService', () {
    final now = DateTime.utc(2026, 12, 19);
    GroupOrder buildGroup(GroupStatus status) => GroupOrder(
      id: 'g1',
      title: 'Block A',
      creatorUid: 'creator',
      platform: RetailerPlatform.blinkit,
      targetAmountPaise: 10000,
      combinedSubtotalPaise: 12000,
      status: status,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 2)),
    );

    test('rejects unauthorized lock and supports idempotent creator lock', () {
      final open = buildGroup(GroupStatus.targetReached);

      expect(
        () => GroupLockService.lock(group: open, actorUid: 'random_user'),
        throwsStateError,
      );

      final locked = GroupLockService.lock(group: open, actorUid: 'creator');
      expect(locked.status, GroupStatus.locked);

      // Idempotent duplicate lock
      final lockedAgain = GroupLockService.lock(
        group: locked,
        actorUid: 'creator',
      );
      expect(lockedAgain.status, GroupStatus.locked);

      // Unlock restores TARGET_REACHED
      final unlocked = GroupLockService.unlock(
        group: locked,
        actorUid: 'creator',
      );
      expect(unlocked.status, GroupStatus.targetReached);
    });

    test('rejects invalid transition from terminal COMPLETED state', () {
      final completed = buildGroup(GroupStatus.completed);
      expect(
        () => GroupLockService.lock(group: completed, actorUid: 'creator'),
        throwsStateError,
      );
    });
  });
}
