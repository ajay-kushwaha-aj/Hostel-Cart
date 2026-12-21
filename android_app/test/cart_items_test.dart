import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/cart_items/data/cart_repository.dart';
import 'package:hostelcart/features/cart_items/presentation/cart_controller.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';
import 'package:hostelcart/features/group_orders/presentation/group_orders_controller.dart';

void main() {
  group('CartValidators', () {
    test('parses INR text strictly into integer paise', () {
      expect(CartValidators.parseRupeesToPaise('65'), 6500);
      expect(CartValidators.parseRupeesToPaise('65.5'), 6550);
      expect(CartValidators.parseRupeesToPaise('65.99'), 6599);
      expect(CartValidators.parseRupeesToPaise('65.999'), isNull);
      expect(CartValidators.parseRupeesToPaise('-10'), isNull);
      expect(CartValidators.parseRupeesToPaise('abc'), isNull);
    });

    test('validates HTTPS retailer URL allowlist', () {
      expect(CartValidators.validateOptionalUrl(''), isNull);
      expect(
        CartValidators.validateOptionalUrl('https://blinkit.com/prn/milk'),
        isNull,
      );
      expect(
        CartValidators.validateOptionalUrl('http://blinkit.com/prn/milk'),
        isNotNull,
      );
      expect(
        CartValidators.validateOptionalUrl('https://evil.example.com/item'),
        isNotNull,
      );
    });

    test(
      'extracts readable product name from retailer URL slugs without scraping',
      () {
        expect(
          CartValidators.extractProductNameFromUrl(
            'https://blinkit.com/prn/amul-taaza-toned-fresh-milk/prid/19512',
          ),
          'Amul Taaza Toned Fresh Milk',
        );
        expect(
          CartValidators.extractProductNameFromUrl(
            'https://www.zeptonow.com/pn/britannia-brown-bread/pvid/a1b2c3d4-e5f6-7890-abcd-ef1234567890',
          ),
          'Britannia Brown Bread',
        );
        expect(
          CartValidators.extractProductNameFromUrl(
            'Check this out on Blinkit! https://blinkit.com/prn/maggi_masala_noodles/prid/42?utm_source=share.',
          ),
          'Maggi Masala Noodles',
        );
        expect(
          CartValidators.extractProductNameFromUrl(
            'https://www.amazon.in/Tata-Salt-Vacuum-Evaporated/dp/B07575L76H?th=1',
          ),
          'Tata Salt Vacuum Evaporated',
        );
        expect(
          CartValidators.extractProductNameFromUrl(
            'https://evil.example.com/prn/fake-product/123',
          ),
          isNull,
        );
      },
    );

    test('extractFirstUrl pulls clean HTTPS URL from mixed share text', () {
      expect(
        CartValidators.extractFirstUrl(
          'Buy now: https://www.zeptonow.com/pn/amul-butter/pvid/1234, limited stock!',
        ),
        'https://www.zeptonow.com/pn/amul-butter/pvid/1234',
      );
      expect(CartValidators.extractFirstUrl('no link here'), isNull);
    });
  });

  group('InMemoryCartRepository', () {
    late InMemoryCartRepository repo;

    setUp(() {
      repo = InMemoryCartRepository();
    });

    test('calculates integer-paise subtotals and excludes removed items', () {
      final i1 = repo.addItem(
        groupId: 'g1',
        ownerUid: 'u1',
        isGroupEditable: true,
        productName: 'Milk 500 ml',
        quantity: 2,
        unitPricePaise: 3250,
      );
      repo.addItem(
        groupId: 'g1',
        ownerUid: 'u2',
        isGroupEditable: true,
        productName: 'Bread',
        quantity: 1,
        unitPricePaise: 4500,
      );

      var totals = repo.calculateTotals('g1');
      expect(totals.combinedSubtotalPaise, 11000);
      expect(totals.subtotalByOwnerPaise['u1'], 6500);
      expect(totals.subtotalByOwnerPaise['u2'], 4500);

      repo.removeItem(itemId: i1.id, actorUid: 'u1', isGroupEditable: true);
      totals = repo.calculateTotals('g1');
      expect(totals.combinedSubtotalPaise, 4500);
      expect(totals.subtotalByOwnerPaise.containsKey('u1'), isFalse);
    });

    test('denies cross-user edits, locked mutations, and stale versions', () {
      final item = repo.addItem(
        groupId: 'g1',
        ownerUid: 'u1',
        isGroupEditable: true,
        productName: 'Eggs',
        quantity: 1,
        unitPricePaise: 7000,
      );

      // Cross-user edit denied
      expect(
        () => repo.updateItem(
          itemId: item.id,
          actorUid: 'u2',
          isGroupEditable: true,
          expectedVersion: item.version,
          productName: 'Hacked',
          quantity: 1,
          unitPricePaise: 100,
        ),
        throwsStateError,
      );

      // Locked group rejects mutations
      expect(
        () => repo.addItem(
          groupId: 'g1',
          ownerUid: 'u1',
          isGroupEditable: false,
          productName: 'Late Item',
          quantity: 1,
          unitPricePaise: 1000,
        ),
        throwsStateError,
      );

      // Version increments on update, stale version rejected
      final updated = repo.updateItem(
        itemId: item.id,
        actorUid: 'u1',
        isGroupEditable: true,
        expectedVersion: 1,
        productName: 'Eggs (12 pack)',
        quantity: 1,
        unitPricePaise: 8500,
      );
      expect(updated.version, 2);

      expect(
        () => repo.updateItem(
          itemId: item.id,
          actorUid: 'u1',
          isGroupEditable: true,
          expectedVersion: 1,
          productName: 'Stale',
          quantity: 1,
          unitPricePaise: 9000,
        ),
        throwsStateError,
      );
    });
  });

  group('CartController <-> GroupOrdersController sync', () {
    test(
      'transitions group between OPEN and TARGET_REACHED dynamically',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final group = await container
            .read(groupOrdersProvider.notifier)
            .createGroup(
              creatorUid: 'u1',
              creatorName: 'Ajay',
              title: 'Snacks',
              platform: RetailerPlatform.blinkit,
              targetAmountPaise: 10000,
              splitMethod: SplitMethod.proportional,
            );

        final added = container
            .read(cartControllerProvider.notifier)
            .addItem(
              groupId: group.id,
              ownerUid: 'u1',
              productName: 'Oats',
              quantity: 1,
              unitPricePaise: 12000,
            );

        var current = container
            .read(groupOrdersProvider.notifier)
            .findById(group.id)!;
        expect(current.combinedSubtotalPaise, 12000);
        expect(current.status, GroupStatus.targetReached);

        container
            .read(cartControllerProvider.notifier)
            .removeItem(groupId: group.id, itemId: added.id, actorUid: 'u1');

        current = container
            .read(groupOrdersProvider.notifier)
            .findById(group.id)!;
        expect(current.combinedSubtotalPaise, 0);
        expect(current.status, GroupStatus.open);
      },
    );
  });
}
