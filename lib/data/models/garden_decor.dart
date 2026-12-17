class GardenDecor {
  const GardenDecor({
    required this.id,
    required this.uid,
    required this.decorItemId,
    required this.slotIndex,
    required this.placedAt,
  });

  final String id;
  final String uid;
  final String decorItemId;
  final int slotIndex;
  final DateTime placedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'decorItemId': decorItemId,
        'slotIndex': slotIndex,
        'placedAt': placedAt.toIso8601String(),
      };

  factory GardenDecor.fromMap(Map<String, dynamic> map) => GardenDecor(
        id: map['id'] as String,
        uid: map['uid'] as String,
        decorItemId: (map['decorItemId'] as String?) ?? 'decor_stone_lantern',
        slotIndex: (map['slotIndex'] as num?)?.toInt() ?? 0,
        placedAt: DateTime.tryParse((map['placedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
