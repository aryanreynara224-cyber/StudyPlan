import 'dart:math';
import '../constants/plant_catalog.dart';
import '../../data/models/reward_drop.dart';
import '../../data/models/task_item.dart';

class RewardEngine {
  RewardEngine._();

  static final Random _random = Random();

  static int xpForTask(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 25;
      case TaskPriority.medium:
        return 40;
      case TaskPriority.high:
        return 60;
      case TaskPriority.urgent:
        return 85;
    }
  }

  static ItemRarity rollRarity(TaskPriority priority, {Random? rng}) {
    final r = (rng ?? _random).nextDouble();
    // Higher priority slightly improves rare+ odds while keeping system fair
    final bonus = switch (priority) {
      TaskPriority.low => 0.0,
      TaskPriority.medium => 0.03,
      TaskPriority.high => 0.07,
      TaskPriority.urgent => 0.12,
    };

    if (r < 0.03 + bonus * 0.35) return ItemRarity.legendary;
    if (r < 0.10 + bonus * 0.65) return ItemRarity.epic;
    if (r < 0.26 + bonus) return ItemRarity.rare;
    if (r < 0.56 + bonus) return ItemRarity.uncommon;
    return ItemRarity.common;
  }

  static RewardDrop rollTaskReward({
    required String uid,
    required TaskItem task,
    required String rewardId,
    Random? rng,
  }) {
    final random = rng ?? _random;
    final rarity = rollRarity(task.priority, rng: random);
    var pool =
        PlantCatalog.items.where((item) => item.rarity == rarity).toList();
    if (pool.isEmpty) {
      pool = PlantCatalog.items;
    }
    final chosen = pool[random.nextInt(pool.length)];
    final baseXp = xpForTask(task.priority);
    final rarityBonusXp = switch (rarity) {
      ItemRarity.common => 0,
      ItemRarity.uncommon => 10,
      ItemRarity.rare => 20,
      ItemRarity.epic => 35,
      ItemRarity.legendary => 60,
    };

    return RewardDrop(
      id: rewardId,
      uid: uid,
      itemId: chosen.id,
      rarity: chosen.rarity,
      xpGained: baseXp + rarityBonusXp,
      sourceTaskId: task.id,
      receivedAt: DateTime.now(),
    );
  }
}
