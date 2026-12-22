import '../domain/cart_item_models.dart';

abstract final class CartValidators {
  static const int minQuantity = 1;
  static const int maxQuantity = 99;
  static const int maxUnitPricePaise = 5000000; // ₹50,000

  static const Set<String> _allowedHosts = {
    'zeptonow.com',
    'www.zeptonow.com',
    'blinkit.com',
    'www.blinkit.com',
    'swiggy.com',
    'www.swiggy.com',
    'instamart.swiggy.com',
    'bigbasket.com',
    'www.bigbasket.com',
    'flipkart.com',
    'www.flipkart.com',
    'amazon.in',
    'www.amazon.in',
  };

  static String? validateProductName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Product name is required.';
    if (trimmed.length < 2) return 'Enter at least 2 characters.';
    if (trimmed.length > 100) {
      return 'Product name must be under 100 characters.';
    }
    return null;
  }

  static String? validateQuantity(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < minQuantity || parsed > maxQuantity) {
      return 'Enter a quantity between $minQuantity and $maxQuantity.';
    }
    return null;
  }

  /// Parses INR text (e.g. `65` or `65.50`) strictly into integer paise.
  static int? parseRupeesToPaise(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(trimmed);
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final fractionRaw = match.group(2) ?? '';
    final paise = int.parse(fractionRaw.padRight(2, '0'));
    return (rupees * 100) + paise;
  }

  static String? validatePriceRupees(String? value) {
    final paise = parseRupeesToPaise(value);
    if (paise == null || paise <= 0) {
      return 'Enter a valid positive price (e.g. 65 or 65.50).';
    }
    if (paise > maxUnitPricePaise) {
      return 'Price exceeds the allowed limit.';
    }
    return null;
  }

  static String? validateOptionalUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Only valid HTTPS product links are allowed.';
    }
    if (!_allowedHosts.contains(uri.host.toLowerCase())) {
      return 'Use a supported retailer link (Zepto, Blinkit, Swiggy, Flipkart, or Amazon).';
    }
    return null;
  }

  /// Extracts the first `https://...` URL found in pasted text (for example
  /// WhatsApp or quick-commerce share messages containing extra prose).
  static String? extractFirstUrl(String rawText) {
    final match = RegExp(
      r'https://[^\s<>"\)\]]+',
      caseSensitive: false,
    ).firstMatch(rawText.trim());
    if (match == null) return null;
    // Strip common trailing punctuation from pasted prose.
    return match.group(0)!.replaceAll(RegExp(r'[.,;:!?]+$'), '');
  }

  /// Extracts a human-readable product name strictly from the URL path slug
  /// (zero network requests / zero scraping). Also accepts full share messages
  /// containing an HTTPS retailer URL. Returns `null` if no usable slug exists.
  ///
  /// Examples:
  /// - `https://blinkit.com/prn/amul-taaza-toned-milk/prid/19512` -> `Amul Taaza Toned Milk`
  /// - `Check this out https://www.zeptonow.com/pn/britannia-brown-bread/pvid/abc?ref=1` -> `Britannia Brown Bread`
  static String? extractProductNameFromUrl(String rawInput) {
    final extractedUrl = extractFirstUrl(rawInput);
    if (extractedUrl == null || validateOptionalUrl(extractedUrl) != null) {
      return null;
    }
    final uri = Uri.tryParse(extractedUrl);
    if (uri == null) return null;

    const skipSegments = {
      'prn',
      'prid',
      'pn',
      'pvid',
      'dp',
      'p',
      'itm',
      'pd',
      's',
      'product',
      'products',
      'instamart',
      'item',
      'items',
      'gp',
      'ref',
      'buy',
    };

    String? bestSlug;
    for (final seg in uri.pathSegments) {
      final clean = Uri.decodeComponent(seg).trim().toLowerCase();
      if (clean.isEmpty || skipSegments.contains(clean)) continue;
      // Skip pure numeric/hex/UUID/ASIN-like IDs
      if (RegExp(r'^[0-9a-f-]{8,}$').hasMatch(clean) ||
          RegExp(r'^\d+$').hasMatch(clean) ||
          RegExp(r'^b0[0-9a-z]{8}$').hasMatch(clean)) {
        continue;
      }
      final hasSeparator = clean.contains('-') || clean.contains('_');
      if (hasSeparator &&
          (bestSlug == null || clean.length > bestSlug.length)) {
        bestSlug = clean;
      }
    }

    if (bestSlug == null) return null;
    final words = bestSlug
        .split(RegExp(r'[-_]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    if (words.length < 2) return null;
    return words.length > 100 ? words.substring(0, 100).trim() : words;
  }
}

class CartTotals {
  const CartTotals({
    required this.combinedSubtotalPaise,
    required this.subtotalByOwnerPaise,
  });

  final int combinedSubtotalPaise;
  final Map<String, int> subtotalByOwnerPaise;
}

abstract class CartRepository {
  List<CartItem> getItemsForGroup(String groupId);

  CartTotals calculateTotals(String groupId);

  CartItem addItem({
    required String groupId,
    required String ownerUid,
    required bool isGroupEditable,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  });

  CartItem updateItem({
    required String itemId,
    required String actorUid,
    required bool isGroupEditable,
    required int expectedVersion,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  });

  CartItem removeItem({
    required String itemId,
    required String actorUid,
    required bool isGroupEditable,
  });
}

/// Local in-memory cart repository enforcing ownership, bounds, and
/// optimistic concurrency (`expectedVersion`). Production writes execute
/// exclusively inside trusted Cloud Functions (`addCartItem`, `updateCartItem`,
/// `removeCartItem`).
class InMemoryCartRepository implements CartRepository {
  final List<CartItem> _items = [];
  int _seq = 1;

  @override
  List<CartItem> getItemsForGroup(String groupId) {
    return List.unmodifiable(
      _items.where((i) => i.groupId == groupId && i.isActive),
    );
  }

  @override
  CartTotals calculateTotals(String groupId) {
    final byOwner = <String, int>{};
    var combined = 0;
    for (final item in _items) {
      if (item.groupId != groupId || !item.isActive) continue;
      final sub = item.subtotalPaise;
      combined += sub;
      byOwner[item.ownerUid] = (byOwner[item.ownerUid] ?? 0) + sub;
    }
    return CartTotals(
      combinedSubtotalPaise: combined,
      subtotalByOwnerPaise: byOwner,
    );
  }

  @override
  CartItem addItem({
    required String groupId,
    required String ownerUid,
    required bool isGroupEditable,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  }) {
    if (!isGroupEditable) {
      throw StateError('This group is locked and cannot accept item changes.');
    }
    if (quantity < CartValidators.minQuantity ||
        quantity > CartValidators.maxQuantity) {
      throw ArgumentError('Quantity is out of bounds.');
    }
    if (unitPricePaise <= 0 ||
        unitPricePaise > CartValidators.maxUnitPricePaise) {
      throw ArgumentError('unitPricePaise is out of bounds.');
    }
    final urlError = CartValidators.validateOptionalUrl(productUrl);
    if (urlError != null) {
      throw ArgumentError(urlError);
    }

    final now = DateTime.now().toUtc();
    final item = CartItem(
      id: 'item_${_seq++}',
      groupId: groupId,
      ownerUid: ownerUid,
      productName: productName.trim(),
      quantity: quantity,
      unitPricePaise: unitPricePaise,
      productUrl: (productUrl?.trim().isEmpty ?? true)
          ? null
          : productUrl!.trim(),
      note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _items.add(item);
    return item;
  }

  @override
  CartItem updateItem({
    required String itemId,
    required String actorUid,
    required bool isGroupEditable,
    required int expectedVersion,
    required String productName,
    required int quantity,
    required int unitPricePaise,
    String? productUrl,
    String? note,
  }) {
    if (!isGroupEditable) {
      throw StateError('This group is locked and cannot accept item changes.');
    }
    final index = _items.indexWhere((i) => i.id == itemId && i.isActive);
    if (index < 0) throw StateError('Item not found.');

    final existing = _items[index];
    if (existing.ownerUid != actorUid) {
      throw StateError('You can only edit your own items.');
    }
    if (existing.version != expectedVersion) {
      throw StateError(
        'This item was updated elsewhere. Refresh and try again.',
      );
    }
    if (quantity < CartValidators.minQuantity ||
        quantity > CartValidators.maxQuantity) {
      throw ArgumentError('Quantity is out of bounds.');
    }
    if (unitPricePaise <= 0 ||
        unitPricePaise > CartValidators.maxUnitPricePaise) {
      throw ArgumentError('unitPricePaise is out of bounds.');
    }
    final urlError = CartValidators.validateOptionalUrl(productUrl);
    if (urlError != null) {
      throw ArgumentError(urlError);
    }

    final updated = existing.copyWith(
      productName: productName.trim(),
      quantity: quantity,
      unitPricePaise: unitPricePaise,
      productUrl: (productUrl?.trim().isEmpty ?? true)
          ? null
          : productUrl!.trim(),
      clearUrl: productUrl?.trim().isEmpty ?? true,
      note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      clearNote: note?.trim().isEmpty ?? true,
      version: existing.version + 1,
      updatedAt: DateTime.now().toUtc(),
    );
    _items[index] = updated;
    return updated;
  }

  @override
  CartItem removeItem({
    required String itemId,
    required String actorUid,
    required bool isGroupEditable,
  }) {
    if (!isGroupEditable) {
      throw StateError('This group is locked and cannot accept item changes.');
    }
    final index = _items.indexWhere((i) => i.id == itemId && i.isActive);
    if (index < 0) throw StateError('Item not found.');

    final existing = _items[index];
    if (existing.ownerUid != actorUid) {
      throw StateError('You can only remove your own items.');
    }

    final removed = existing.copyWith(
      status: CartItemStatus.removed,
      version: existing.version + 1,
      updatedAt: DateTime.now().toUtc(),
    );
    _items[index] = removed;
    return removed;
  }
}
