import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/checkout/domain/checkout_models.dart';
import 'package:hostelcart/features/checkout/presentation/checkout_controller.dart';
import 'package:hostelcart/features/cost_splitting/domain/cost_splitting.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';

void main() {
  final now = DateTime.utc(2026, 12, 19);
  final sampleGroup = GroupOrder(
    id: 'g1',
    title: 'Block A',
    creatorUid: 'creator',
    checkoutCoordinatorUid: 'coord',
    platform: RetailerPlatform.blinkit,
    targetAmountPaise: 10000,
    combinedSubtotalPaise: 10000,
    status: GroupStatus.readyForCheckout,
    createdAt: now,
    expiresAt: now.add(const Duration(hours: 2)),
    participants: const [
      GroupParticipant(
        uid: 'u1',
        displayName: 'Ajay',
        role: ParticipantRole.participant,
        contributionAmountPaise: 6000,
      ),
      GroupParticipant(
        uid: 'u2',
        displayName: 'Rohan',
        role: ParticipantRole.participant,
        contributionAmountPaise: 4000,
      ),
    ],
  );

  group('RetailerHandoffUrls', () {
    test('allows only known HTTPS retailer domains', () {
      expect(
        RetailerHandoffUrls.isValidRetailerUrl('https://blinkit.com/'),
        isTrue,
      );
      expect(
        RetailerHandoffUrls.isValidRetailerUrl('http://blinkit.com/'),
        isFalse,
      );
      expect(
        RetailerHandoffUrls.isValidRetailerUrl('https://phishing.example.com/'),
        isFalse,
      );
    });
  });

  group('CheckoutController', () {
    test('reconciles final bill idempotently and tracks payment status', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(checkoutControllerProvider.notifier);

      final r1 = controller.confirmAndReconcile(
        group: sampleGroup,
        actorUid: 'coord',
        actualCharges: const ChargeBreakdown(
          deliveryPaise: 2500,
          platformFeePaise: 500,
          discountPaise: 1000,
        ),
        orderReference: 'ORD-1001',
      );
      expect(r1.finalPayablePaise, 12000);

      // Duplicate order confirmation with same reference is idempotent
      final r2 = controller.confirmAndReconcile(
        group: sampleGroup,
        actorUid: 'coord',
        actualCharges: const ChargeBreakdown(deliveryPaise: 9999),
        orderReference: 'ORD-1001',
      );
      expect(identical(r1, r2), isTrue);

      // Participant self-reports payment, coordinator acknowledges
      controller.reportOwnPayment(
        groupId: 'g1',
        uid: 'u1',
        referenceNote: 'UPI external',
      );
      var status = container
          .read(checkoutControllerProvider)
          .paymentsByGroup['g1']!['u1']!
          .status;
      expect(status, ExternalPaymentStatus.paidReported);

      // Unauthorized user cannot acknowledge
      expect(
        () => controller.acknowledgePayment(
          groupId: 'g1',
          targetUid: 'u1',
          coordinatorUid: 'random',
          group: sampleGroup,
        ),
        throwsStateError,
      );

      controller.acknowledgePayment(
        groupId: 'g1',
        targetUid: 'u1',
        coordinatorUid: 'coord',
        group: sampleGroup,
      );
      status = container
          .read(checkoutControllerProvider)
          .paymentsByGroup['g1']!['u1']!
          .status;
      expect(status, ExternalPaymentStatus.acknowledged);
    });

    test('rejects reconciliation by unauthorized participant', () {
      expect(
        () => CheckoutService.reconcileFinalBill(
          group: sampleGroup,
          actorUid: 'u1',
          actualCharges: const ChargeBreakdown(deliveryPaise: 1500),
          orderReference: 'ORD-1002',
        ),
        throwsStateError,
      );
    });
  });
}
