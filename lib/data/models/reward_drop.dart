import '../../core/constants/plant_catalog.dart';

class RewardDrop {
  const RewardDrop({
    required this.id,
    required this.uid,
    required this.itemId,
    required this.rarity,
    required this.xpGained,
    required this.sourceTaskId,
    required this.receivedAt,
  });

  final String id;
  final String uid;
  final String itemId;
  final ItemRarity rarity;
  final int xpGained;
  final String sourceTaskId;
  final DateTime receivedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'itemId': itemId,
        'rarity': rarity.name,
        'xpGained': xpGained,
        'sourceTaskId': sourceTaskId,
        'receivedAt': receivedAt.toIso8601String(),
      };

  factory RewardDrop.fromMap(Map<String, dynamic> map) => RewardDrop(
        id: map['id'] as String,
        uid: map['uid'] as String,
        itemId: (map['itemId'] as String?) ?? '',
        rarity: ItemRarity.values.firstWhere(
          (e) => e.name == map['rarity'],
          orElse: () => ItemRarity.common,
        ),
        xpGained: (map['xpGained'] as num?)?.toInt() ?? 25,
        sourceTaskId: (map['sourceTaskId'] as String?) ?? '',
        receivedAt: DateTime.tryParse((map['receivedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
