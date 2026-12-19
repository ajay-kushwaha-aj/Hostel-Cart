import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../group_orders/presentation/group_orders_controller.dart';
import '../data/cart_repository.dart';
import '../domain/cart_item_models.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return InMemoryCartRepository();
});

class CartController extends Notifier<Map<String, List<CartItem>>> {
  @override
  Map<String, List<CartItem>> build() => const {};

  List<CartItem> itemsForGroup(String groupId) {
    return state[groupId] ?? const [];
  }

  void _refreshGroup(String groupId) {
    final repo = ref.read(cartRepositoryProvider);
    final items = repo.getItemsForGroup(groupId);
    final totals = repo.calculateTotals(groupId);

    state = {...state, groupId: items};

    ref
        .read(groupOrdersProvider.notifier)
        .syncTotals(
          groupId: groupId,
          combinedSubtotalPaise: totals.combinedSubtotalPaise,
          subtotalByOwnerPaise: totals.subtotalByOwnerPaise,
        );
  }

  CartItem addItem({
    required String groupId,
    required String ownerUid,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  }) {
    final group = ref.read(groupOrdersProvider.notifier).findById(groupId);
    final isEditable = group?.status.isEditable ?? false;

    final added = ref
        .read(cartRepositoryProvider)
        .addItem(
          groupId: groupId,
          ownerUid: ownerUid,
          isGroupEditable: isEditable,
          productName: productName,
          quantity: quantity,
          unitPricePaise: unitPricePaise,
          productUrl: productUrl,
          note: note,
        );
    _refreshGroup(groupId);
    return added;
  }

  CartItem updateItem({
    required String groupId,
    required String itemId,
    required String actorUid,
    required int expectedVersion,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  }) {
    final group = ref.read(groupOrdersProvider.notifier).findById(groupId);
    final isEditable = group?.status.isEditable ?? false;

    final updated = ref
        .read(cartRepositoryProvider)
        .updateItem(
          itemId: itemId,
          actorUid: actorUid,
          isGroupEditable: isEditable,
          expectedVersion: expectedVersion,
          productName: productName,
          quantity: quantity,
          unitPricePaise: unitPricePaise,
          productUrl: productUrl,
          note: note,
        );
    _refreshGroup(groupId);
    return updated;
  }

  void removeItem({
    required String groupId,
    required String itemId,
    required String actorUid,
  }) {
    final group = ref.read(groupOrdersProvider.notifier).findById(groupId);
    final isEditable = group?.status.isEditable ?? false;

    ref
        .read(cartRepositoryProvider)
        .removeItem(
          itemId: itemId,
          actorUid: actorUid,
          isGroupEditable: isEditable,
        );
    _refreshGroup(groupId);
  }
}

final cartControllerProvider =
    NotifierProvider<CartController, Map<String, List<CartItem>>>(
      CartController.new,
    );
