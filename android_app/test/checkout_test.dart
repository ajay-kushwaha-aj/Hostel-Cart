import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/core/theme/app_theme.dart';
import 'package:hostelcart/features/cart_items/domain/cart_item_models.dart';
import 'package:hostelcart/features/checkout/domain/checkout_models.dart';
import 'package:hostelcart/features/checkout/presentation/checkout_controller.dart';
import 'package:hostelcart/features/checkout/presentation/checkout_screen.dart';
import 'package:hostelcart/features/cost_splitting/domain/cost_splitting.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';
import 'package:hostelcart/features/group_orders/presentation/group_orders_controller.dart';
import 'package:material_ui/material_ui.dart';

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

    test('builds complete checkout manifest with merged quantities and contributors', () {
      final manifest = CheckoutService.buildManifest(
        group: sampleGroup,
        items: [
          CartItem(
            id: 'i1',
            groupId: 'g1',
            ownerUid: 'u1',
            productName: 'Maggi Pack',
            quantity: 2,
            unitPricePaise: 1400,
            createdAt: now,
            updatedAt: now,
          ),
          CartItem(
            id: 'i2',
            groupId: 'g1',
            ownerUid: 'u2',
            productName: 'maggi pack',
            quantity: 3,
            unitPricePaise: 1400,
            note: 'Masala flavor',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      expect(manifest.items.length, 1);
      expect(manifest.items.first.totalQuantity, 5);
      expect(manifest.items.first.subtotalPaise, 7000);
      expect(manifest.items.first.contributorNames, ['Ajay', 'Rohan']);
      expect(manifest.items.first.notes, ['Masala flavor']);
      expect(manifest.hasOfficialIntegration, isFalse);
      expect(manifest.toClipboardText(), contains('Maggi Pack × 5'));
    });

    test('splits delivery, handling, and other charges proportionally when requested', () {
      final result = CheckoutService.reconcileFinalBill(
        group: sampleGroup,
        actorUid: 'coord',
        actualCharges: const ChargeBreakdown(
          deliveryPaise: 2000,
          handlingPaise: 500,
          otherSharedPaise: 500,
        ),
        orderReference: 'LOCK-PROP-1',
        splitMethodOverride: SplitMethod.proportional,
      );

      // Total charges = 3000 paise (60% Ajay = 1800, 40% Rohan = 1200)
      expect(result.finalPayablePaise, 13000);
      final ajay = result.shares.firstWhere((s) => s.uid == 'u1');
      final rohan = result.shares.firstWhere((s) => s.uid == 'u2');
      expect(ajay.allocatedSharedChargePaise, 1800);
      expect(ajay.totalDuePaise, 7800);
      expect(rohan.allocatedSharedChargePaise, 1200);
      expect(rohan.totalDuePaise, 5200);
    });

    testWidgets(
      'CheckoutScreen renders cleanly under AppTheme when bill is saved (Unsave button inside Row)',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final created = await container
            .read(groupOrdersProvider.notifier)
            .createGroup(
              creatorUid: 'local_dev_user',
              creatorName: 'Ajay',
              title: 'Zepto Hostel Cart',
              platform: RetailerPlatform.zepto,
              targetAmountPaise: 19900,
              splitMethod: SplitMethod.equal,
              organizerUpiId: 'ajay@upi',
            );

        container
            .read(checkoutControllerProvider.notifier)
            .confirmAndReconcile(
              group: created,
              actorUid: 'local_dev_user',
              actualCharges: const ChargeBreakdown(
                deliveryPaise: 2000,
                handlingPaise: 500,
              ),
              orderReference: 'LOCK-TEST-1',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light,
              home: CheckoutScreen(groupId: created.id),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Order Summary'), findsOneWidget);
        expect(find.text('ajay@upi'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Unsave'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Saved'), findsOneWidget);
        expect(find.text('Unsave'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Final Checkout'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Final Checkout'), findsOneWidget);
      },
    );
  });
}
