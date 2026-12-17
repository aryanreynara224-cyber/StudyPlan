import 'dart:math' as math;
import '../constants/plant_catalog.dart';
import '../../data/models/garden_plant.dart';

class PlantSimulationEngine {
  PlantSimulationEngine._();

  /// Computes updated plant state strictly from real elapsed wall-clock time
  /// between [plant.lastSimulatedAt] and [now].
  /// Works identically after app close, offline periods, or device restarts.
  static GardenPlant simulateAt(GardenPlant plant, DateTime now) {
    if (plant.isHarvested) return plant;
    if (!now.isAfter(plant.lastSimulatedAt)) return plant;

    final species = PlantCatalog.findSpecies(plant.speciesId);
    final growthHours = species?.growthDurationHours ?? 18.0;
    final waterIntervalHours = species?.waterIntervalHours ?? 20.0;

    final potItem = PlantCatalog.findItem(plant.potItemId);
    final potWaterRetention =
        (potItem != null && potItem.effectValue > 1.0) ? potItem.effectValue : 1.0;

    final elapsedHours =
        now.difference(plant.lastSimulatedAt).inSeconds / 3600.0;
    if (elapsedHours <= 0) return plant;

    // 1. Water decay (100% drains across waterIntervalHours * potWaterRetention)
    final waterDrainPerHour = 100.0 / (waterIntervalHours * potWaterRetention);
    final newWater =
        (plant.waterLevel - (elapsedHours * waterDrainPerHour)).clamp(0.0, 100.0);

    // 2. Hours spent completely dry (waterLevel == 0)
    double dryHours = 0.0;
    if (newWater <= 0.0) {
      final hoursToDrain = plant.waterLevel / waterDrainPerHour;
      dryHours = math.max(0.0, elapsedHours - hoursToDrain);
    }

    // 3. Health & wilting mechanics:
    // Neglecting water for 48-72h causes wilting (health drops ~1.8/hr when dry).
    double newHealth = plant.health;
    if (dryHours > 0) {
      // Gradual health loss once completely dry; reaches wilt threshold around 48-60h
      newHealth = (newHealth - dryHours * 1.65).clamp(0.0, 100.0);
    } else if (newWater >= 45.0 && plant.health < 100.0) {
      // Slow natural recovery while well-watered
      newHealth = (newHealth + elapsedHours * 1.2).clamp(0.0, 100.0);
    }

    final isWilted = newHealth <= 25.0 ||
        (newWater <= 0.0 &&
            now.difference(plant.lastWateredAt).inHours >= 54);

    // 4. Growth calculation (paused if wilted or zero water; boosted if fertilized)
    double effectiveGrowthHours = 0.0;
    if (!isWilted && plant.waterLevel > 0.0) {
      final hydratedFraction = newWater > 0.0
          ? 1.0
          : (plant.waterLevel / waterDrainPerHour / elapsedHours).clamp(0.0, 1.0);
      double multiplier = 1.0;
      if (plant.fertilizedUntil != null &&
          plant.fertilizedUntil!.isAfter(plant.lastSimulatedAt)) {
        final fertEnd = plant.fertilizedUntil!.isBefore(now)
            ? plant.fertilizedUntil!
            : now;
        final fertSeconds =
            fertEnd.difference(plant.lastSimulatedAt).inSeconds;
        final fertFraction =
            (fertSeconds / math.max(1, now.difference(plant.lastSimulatedAt).inSeconds))
                .clamp(0.0, 1.0);
        multiplier = 1.0 + (plant.fertilizerMultiplier - 1.0) * fertFraction;
      }
      // Pot bonus for Royal Gold
      if (plant.potItemId == 'pot_royal_gold') {
        multiplier *= 1.25;
      }
      effectiveGrowthHours = elapsedHours * hydratedFraction * multiplier;
    }

    final newProgress =
        (plant.growthProgress + (effectiveGrowthHours / growthHours))
            .clamp(0.0, 1.0);

    final newStage = stageForProgress(newProgress);

    return plant.copyWith(
      growthProgress: newProgress,
      growthStage: newStage,
      waterLevel: newWater,
      health: newHealth,
      lastSimulatedAt: now,
      isWilted: isWilted,
      clearFertilizer:
          plant.fertilizedUntil != null && plant.fertilizedUntil!.isBefore(now),
    );
  }

  static PlantGrowthStage stageForProgress(double progress) {
    if (progress < 0.12) return PlantGrowthStage.seed;
    if (progress < 0.28) return PlantGrowthStage.sprout;
    if (progress < 0.50) return PlantGrowthStage.seedling;
    if (progress < 0.76) return PlantGrowthStage.growing;
    if (progress < 1.0) return PlantGrowthStage.mature;
    return PlantGrowthStage.bloom;
  }

  static GardenPlant applyWater(
    GardenPlant plant,
    DateTime now, {
    double waterAmount = 55.0,
  }) {
    final simulated = simulateAt(plant, now);
    final updatedWater = (simulated.waterLevel + waterAmount).clamp(0.0, 100.0);
    final healthBoost = simulated.isWilted ? 35.0 : 12.0;
    final updatedHealth = (simulated.health + healthBoost).clamp(0.0, 100.0);
    return simulated.copyWith(
      waterLevel: updatedWater,
      health: updatedHealth,
      lastWateredAt: now,
      lastSimulatedAt: now,
      isWilted: updatedHealth <= 25.0,
    );
  }

  static GardenPlant applyFertilizer(
    GardenPlant plant,
    DateTime now, {
    required double multiplier,
    int durationHours = 12,
  }) {
    final simulated = simulateAt(plant, now);
    final updatedHealth = (simulated.health + 30.0).clamp(0.0, 100.0);
    return simulated.copyWith(
      health: updatedHealth,
      isWilted: updatedHealth <= 25.0,
      fertilizedUntil: now.add(Duration(hours: durationHours)),
      fertilizerMultiplier: multiplier,
      lastSimulatedAt: now,
    );
  }
}
