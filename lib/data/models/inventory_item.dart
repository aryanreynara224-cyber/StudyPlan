class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.uid,
    required this.itemId,
    required this.quantity,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String itemId;
  final int quantity;
  final DateTime updatedAt;

  InventoryItem copyWith({int? quantity, DateTime? updatedAt}) => InventoryItem(
        id: id,
        uid: uid,
        itemId: itemId,
        quantity: quantity ?? this.quantity,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'itemId': itemId,
        'quantity': quantity,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory InventoryItem.fromMap(Map<String, dynamic> map) => InventoryItem(
        id: map['id'] as String,
        uid: map['uid'] as String,
        itemId: (map['itemId'] as String?) ?? '',
        quantity: (map['quantity'] as num?)?.toInt() ?? 0,
        updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
