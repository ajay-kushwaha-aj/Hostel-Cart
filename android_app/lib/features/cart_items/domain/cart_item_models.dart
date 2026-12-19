enum CartItemStatus { active, removed, unavailable }

class CartItem {
  const CartItem({
    required this.id,
    required this.groupId,
    required this.ownerUid,
    required this.productName,
    required this.quantity,
    required this.unitPricePaise,
    this.productUrl,
    this.note,
    this.status = CartItemStatus.active,
    this.version = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String groupId;
  final String ownerUid;
  final String productName;
  final int quantity;
  final int unitPricePaise;
  final String? productUrl;
  final String? note;
  final CartItemStatus status;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get subtotalPaise => unitPricePaise * quantity;

  bool get isActive => status == CartItemStatus.active;

  CartItem copyWith({
    String? productName,
    int? quantity,
    int? unitPricePaise,
    String? productUrl,
    bool clearUrl = false,
    String? note,
    bool clearNote = false,
    CartItemStatus? status,
    int? version,
    DateTime? updatedAt,
  }) {
    return CartItem(
      id: id,
      groupId: groupId,
      ownerUid: ownerUid,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      productUrl: clearUrl ? null : (productUrl ?? this.productUrl),
      note: clearNote ? null : (note ?? this.note),
      status: status ?? this.status,
      version: version ?? this.version,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
