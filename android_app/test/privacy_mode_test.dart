import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/cart_items/domain/cart_item_models.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';
import 'package:hostelcart/features/privacy/domain/privacy_models.dart';

void main() {
  final now = DateTime.utc(2026, 12, 19);

  GroupOrder buildGroup({
    GroupStatus status = GroupStatus.readyForCheckout,
    bool ownerHides = true,
    String coordinatorUid = 'coord',
  }) {
    return GroupOrder(
      id: 'g1',
      title: 'Block A Essentials',
      creatorUid: 'creator',
      platform: RetailerPlatform.blinkit,
      targetAmountPaise: 19900,
      status: status,
      checkoutCoordinatorUid: coordinatorUid,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 2)),
      participants: [
        GroupParticipant(
          uid: 'owner',
          displayName: 'Owner',
          role: ParticipantRole.participant,
          hideProductsFromParticipants: ownerHides,
        ),
        const GroupParticipant(
          uid: 'peer',
          displayName: 'Peer',
          role: ParticipantRole.participant,
        ),
        const GroupParticipant(
          uid: 'creator',
          displayName: 'Creator',
          role: ParticipantRole.creator,
        ),
        const GroupParticipant(
          uid: 'coord',
          displayName: 'Coordinator',
          role: ParticipantRole.coordinator,
        ),
      ],
    );
  }

  group('PrivacyAccessService (Mandatory Phase 6 Security Gate)', () {
    test('owner can always read own private items', () {
      final group = buildGroup();
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'owner',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
        ),
        isTrue,
      );
    });

    test('denies peer, creator, non-member, and support agent when hidden', () {
      final group = buildGroup();

      for (final viewer in ['peer', 'creator', 'outsider']) {
        expect(
          PrivacyAccessService.canReadItems(
            viewerUid: viewer,
            ownerUid: 'owner',
            group: group,
            ownerHidesProducts: true,
          ),
          isFalse,
          reason: '$viewer must not read hidden items',
        );
      }

      // Routine support/admin denied even if matching coordinator uid
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
          isSupportOrRoutineAdmin: true,
        ),
        isFalse,
      );
    });

    test('coordinator requires explicit GRANTED order-specific consent', () {
      final group = buildGroup(status: GroupStatus.readyForCheckout);

      // No consent
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
        ),
        isFalse,
      );

      // Consent for wrong order
      final wrongOrderConsent = CoordinatorConsent(
        groupId: 'other_group',
        ownerUid: 'owner',
        coordinatorUid: 'coord',
        policyVersion: '1.0',
        status: ConsentStatus.granted,
        requestedAt: now,
      );
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
          consent: wrongOrderConsent,
        ),
        isFalse,
      );

      // Withdrawn consent
      final withdrawn = CoordinatorConsent(
        groupId: 'g1',
        ownerUid: 'owner',
        coordinatorUid: 'coord',
        policyVersion: '1.0',
        status: ConsentStatus.withdrawn,
        requestedAt: now,
      );
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
          consent: withdrawn,
        ),
        isFalse,
      );

      // Valid GRANTED consent in allowed checkout state -> ALLOWED
      final valid = CoordinatorConsent(
        groupId: 'g1',
        ownerUid: 'owner',
        coordinatorUid: 'coord',
        policyVersion: '1.0',
        status: ConsentStatus.granted,
        requestedAt: now,
      );
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: group,
          ownerHidesProducts: true,
          consent: valid,
        ),
        isTrue,
      );

      // Valid consent while group is still OPEN -> DENIED until checkout state
      expect(
        PrivacyAccessService.canReadItems(
          viewerUid: 'coord',
          ownerUid: 'owner',
          group: buildGroup(status: GroupStatus.open),
          ownerHidesProducts: true,
          consent: valid,
        ),
        isFalse,
      );
    });

    test('filterVisibleItems hides private items from peers', () {
      final group = buildGroup(ownerHides: true);
      final items = [
        CartItem(
          id: 'i1',
          groupId: 'g1',
          ownerUid: 'owner',
          productName: 'Sensitive Item',
          quantity: 1,
          unitPricePaise: 5000,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      expect(
        PrivacyAccessService.filterVisibleItems(
          items: items,
          viewerUid: 'peer',
          group: group,
          consentsById: const {},
        ),
        isEmpty,
      );

      expect(
        PrivacyAccessService.filterVisibleItems(
          items: items,
          viewerUid: 'owner',
          group: group,
          consentsById: const {},
        ).length,
        1,
      );
    });
  });

  group('PrivacySafeMessages', () {
    test('strips forbidden private keys from analytics payloads', () {
      final sanitized = PrivacySafeMessages.sanitizeAnalyticsParams({
        'groupId': 'g1',
        'productName': 'Private Product',
        'productUrl': 'https://blinkit.com/secret',
        'itemCount': 3,
        'note': 'Leave at door',
        'email': 'a@b.com',
        'platformId': 'blinkit',
      });

      expect(sanitized.keys, containsAll(['groupId', 'platformId']));
      expect(sanitized.containsKey('productName'), isFalse);
      expect(sanitized.containsKey('productUrl'), isFalse);
      expect(sanitized.containsKey('itemCount'), isFalse);
      expect(sanitized.containsKey('note'), isFalse);
      expect(sanitized.containsKey('email'), isFalse);
    });
  });
}
