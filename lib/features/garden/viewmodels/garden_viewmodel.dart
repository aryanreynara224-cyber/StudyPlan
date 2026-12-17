import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../core/services/garden_sound_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/plant_simulation_engine.dart';
import '../../../data/models/garden_decor.dart';
import '../../../data/models/garden_plant.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

class GardenViewModel extends ChangeNotifier {
  GardenViewModel({
    required UserDataRepository dataRepo,
    required InventoryViewModel inventoryVm,
    required ProfileViewModel profileVm,
    DailyQuestViewModel? dailyQuestVm,
    GardenSoundService? soundService,
  })  : _dataRepo = dataRepo,
        _inventoryVm = inventoryVm,
        _profileVm = profileVm,
        _dailyQuestVm = dailyQuestVm,
        _soundService = soundService ?? GardenSoundService.instance;

  final UserDataRepository _dataRepo;
  final InventoryViewModel _inventoryVm;
  final ProfileViewModel _profileVm;
  final DailyQuestViewModel? _dailyQuestVm;
  final GardenSoundService _soundService;
  final _uuid = const Uuid();

  String? _uid;
  List<GardenPlant> _plants = [];
  List<GardenDecor> _decor = [];
  bool _isLoading = false;

  List<GardenPlant> get plants => _plants;
  List<GardenPlant> get activePlants =>
      _plants.where((p) => !p.isHarvested).toList();
  List<GardenPlant> get harvestedPlants =>
      _plants.where((p) => p.isHarvested).toList();
  List<GardenDecor> get decor => _decor;
  bool get isLoading => _isLoading;

  int get unlockedPlots => _profileVm.profile?.unlockedPlots ?? 6;

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _dataRepo.getPlants(uid),
      _dataRepo.getGardenDecor(uid),
    ]);
    final loaded = results[0] as List<GardenPlant>;
    _decor = results[1] as List<GardenDecor>;

    // Run real-time timestamp simulation for all active plants upon opening
    final now = DateTime.now();
    final List<GardenPlant> simulatedList = [];
    for (final plant in loaded) {
      if (plant.isHarvested) {
        simulatedList.add(plant);
      } else {
        final sim = PlantSimulationEngine.simulateAt(plant, now);
        simulatedList.add(sim);
        if (sim.lastSimulatedAt != plant.lastSimulatedAt ||
            sim.growthStage != plant.growthStage ||
            sim.isWilted != plant.isWilted) {
          await _dataRepo.savePlant(sim);
        }
      }
    }
    _plants = simulatedList;
    _isLoading = false;
    notifyListeners();
  }

  /// Refreshes simulation strictly using elapsed wall-clock timestamps (e.g., on app resume).
  Future<void> simulateNow() async {
    if (_uid == null || _plants.isEmpty) return;
    final now = DateTime.now();
    bool changed = false;
    bool anyGrew = false;
    bool anyBloomed = false;
    final updated = <GardenPlant>[];
    for (final plant in _plants) {
      if (plant.isHarvested) {
        updated.add(plant);
      } else {
        final sim = PlantSimulationEngine.simulateAt(plant, now);
        updated.add(sim);
        if (sim.growthStage.index > plant.growthStage.index) {
          anyGrew = true;
          if (sim.growthStage == PlantGrowthStage.bloom && !sim.isWilted) {
            anyBloomed = true;
          }
        }
        if (sim.growthProgress != plant.growthProgress ||
            sim.growthStage != plant.growthStage ||
            sim.waterLevel != plant.waterLevel ||
            sim.isWilted != plant.isWilted) {
          changed = true;
          await _dataRepo.savePlant(sim);
        }
      }
    }
    if (changed) {
      _plants = updated;
      notifyListeners();
      if (anyBloomed) {
        await _soundService.play(GardenSoundEffect.plantBloom);
      } else if (anyGrew) {
        await _soundService.play(GardenSoundEffect.plantGrow);
      }
    }
  }

  void clearSession() {
    _uid = null;
    _plants = [];
    _decor = [];
    notifyListeners();
  }

  GardenPlant? plantAtPlot(int plotIndex) {
    for (final p in activePlants) {
      if (p.plotIndex == plotIndex) return p;
    }
    return null;
  }

  Future<String?> plantSeed({
    required int plotIndex,
    required String seedItemId,
    String potItemId = 'pot_terracotta',
  }) async {
    final uid = _uid;
    if (uid == null) return 'Silakan login terlebih dahulu.';
    if (plotIndex < 0 || plotIndex >= unlockedPlots) {
      return 'Lahan ini belum terbuka. Naikkan level untuk membukanya!';
    }
    if (plantAtPlot(plotIndex) != null) {
      return 'Lahan ini sudah terisi tanaman.';
    }

    final species = PlantCatalog.findSpeciesBySeed(seedItemId);
    if (species == null) return 'Jenis benih tidak ditemukan.';

    // Consume seed from inventory
    final consumedSeed = await _inventoryVm.consumeItem(seedItemId);
    if (!consumedSeed) {
      return 'Stok benih habis! Selesaikan tugas untuk mendapatkan benih.';
    }

    // Consume custom pot if chosen and not default terracotta (or consume if owned)
    String finalPot = 'pot_terracotta';
    if (potItemId != 'pot_terracotta') {
      final hasPot = await _inventoryVm.consumeItem(potItemId);
      if (hasPot) {
        finalPot = potItemId;
      }
    } else {
      // If user has terracotta pot in inventory, use one; classic terracotta is default starter pot if planting
      await _inventoryVm.consumeItem('pot_terracotta');
    }

    final now = DateTime.now();
    final plant = GardenPlant(
      plantId: _uuid.v4(),
      uid: uid,
      plotIndex: plotIndex,
      speciesId: species.id,
      name: species.name,
      plantType: species.category.name,
      growthStage: PlantGrowthStage.seed,
      growthProgress: 0.0,
      waterLevel: 100.0,
      health: 100.0,
      plantedAt: now,
      lastWateredAt: now,
      lastSimulatedAt: now,
      potItemId: finalPot,
    );

    await _dataRepo.savePlant(plant);
    _plants = [..._plants, plant];

    final settings = _profileVm.settings ?? UserSettings(uid: uid, updatedAt: now);
    unawaited(
      NotificationService.instance.schedulePlantCareNotifications(plant, settings),
    );

    await _profileVm.unlockAchievement('first_plant');
    await _profileVm.recordProductiveActivity(xpDelta: 15, countsForStreak: false);
    await _dailyQuestVm?.recordProgress(DailyQuestType.gardenCare);

    notifyListeners();
    await _soundService.play(GardenSoundEffect.plantSeed);
    return null;
  }

  Future<String?> waterPlant(
    String plantId, {
    String? wateringToolId,
  }) async {
    final idx = _plants.indexWhere((p) => p.plantId == plantId);
    if (idx < 0) return 'Tanaman tidak ditemukan.';

    double waterAmount = 45.0;
    if (wateringToolId != null) {
      final item = PlantCatalog.findItem(wateringToolId);
      final ok = await _inventoryVm.consumeItem(wateringToolId);
      if (!ok) return 'Stok alat penyiram habis.';
      waterAmount = item?.effectValue ?? 60.0;
    }

    final previousStage = _plants[idx].growthStage;
    final now = DateTime.now();
    final updated = PlantSimulationEngine.applyWater(
      _plants[idx],
      now,
      waterAmount: waterAmount,
    );
    await _dataRepo.savePlant(updated);
    _plants[idx] = updated;

    final uid = _uid;
    if (uid != null) {
      final settings =
          _profileVm.settings ?? UserSettings(uid: uid, updatedAt: now);
      unawaited(
        NotificationService.instance
            .schedulePlantCareNotifications(updated, settings),
      );
    }

    await _profileVm.recordProductiveActivity(xpDelta: 10, countsForStreak: true);
    await _dailyQuestVm?.recordProgress(DailyQuestType.gardenCare);
    notifyListeners();
    await _soundService.play(GardenSoundEffect.waterPlant);
    if (updated.growthStage.index > previousStage.index) {
      await _soundService.play(
        updated.growthStage == PlantGrowthStage.bloom && !updated.isWilted
            ? GardenSoundEffect.plantBloom
            : GardenSoundEffect.plantGrow,
      );
    }
    return null;
  }

  Future<String?> fertilizePlant(
    String plantId,
    String fertilizerItemId,
  ) async {
    final idx = _plants.indexWhere((p) => p.plantId == plantId);
    if (idx < 0) return 'Tanaman tidak ditemukan.';

    final item = PlantCatalog.findItem(fertilizerItemId);
    if (item == null || item.type != InventoryItemType.fertilizer) {
      return 'Pupuk tidak valid.';
    }

    final ok = await _inventoryVm.consumeItem(fertilizerItemId);
    if (!ok) return 'Stok pupuk habis!';

    final previousStage = _plants[idx].growthStage;
    final now = DateTime.now();
    final updated = PlantSimulationEngine.applyFertilizer(
      _plants[idx],
      now,
      multiplier: item.effectValue,
      durationHours: fertilizerItemId == 'fert_bloom_boost' ? 24 : 12,
    );
    await _dataRepo.savePlant(updated);
    _plants[idx] = updated;
    await _profileVm.recordProductiveActivity(xpDelta: 15, countsForStreak: true);
    await _dailyQuestVm?.recordProgress(DailyQuestType.gardenCare);
    notifyListeners();
    await _soundService.play(GardenSoundEffect.fertilizePlant);
    if (updated.growthStage.index > previousStage.index) {
      await _soundService.play(
        updated.growthStage == PlantGrowthStage.bloom && !updated.isWilted
            ? GardenSoundEffect.plantBloom
            : GardenSoundEffect.plantGrow,
      );
    }
    return null;
  }

  Future<String?> changePot(String plantId, String newPotItemId) async {
    final idx = _plants.indexWhere((p) => p.plantId == plantId);
    if (idx < 0) return 'Tanaman tidak ditemukan.';
    if (_plants[idx].potItemId == newPotItemId) return null;

    final ok = await _inventoryVm.consumeItem(newPotItemId);
    if (!ok) return 'Stok pot ini tidak tersedia di inventory.';

    final updated = _plants[idx].copyWith(potItemId: newPotItemId);
    await _dataRepo.savePlant(updated);
    _plants[idx] = updated;
    notifyListeners();
    await _soundService.play(GardenSoundEffect.changePot);
    return null;
  }

  Future<int?> harvestPlant(String plantId) async {
    final idx = _plants.indexWhere((p) => p.plantId == plantId);
    if (idx < 0) return null;
    final plant = PlantSimulationEngine.simulateAt(_plants[idx], DateTime.now());
    if (!plant.isReadyToHarvest) return null;

    final harvested = plant.copyWith(isHarvested: true);
    await _dataRepo.savePlant(harvested);
    _plants[idx] = harvested;

    final species = PlantCatalog.findSpecies(plant.speciesId);
    final xp = species?.harvestXp ?? 60;

    final updatedProfile = await _profileVm.recordProductiveActivity(
      xpDelta: xp,
      countsForStreak: true,
      harvestedIncrement: 1,
    );
    await _profileVm.unlockAchievement('first_harvest');
    if ((updatedProfile?.harvestedCount ?? 0) >= 5) {
      await _profileVm.unlockAchievement('collector_5');
    }
    await _dailyQuestVm?.recordProgress(DailyQuestType.gardenCare);

    notifyListeners();
    await _soundService.play(GardenSoundEffect.harvestPlant);
    return xp;
  }

  Future<String?> placeDecor({
    required String decorItemId,
    required int slotIndex,
  }) async {
    final uid = _uid;
    if (uid == null) return 'Silakan login terlebih dahulu.';
    final ok = await _inventoryVm.consumeItem(decorItemId);
    if (!ok) return 'Stok dekorasi habis di inventory.';

    final existingIdx = _decor.indexWhere((d) => d.slotIndex == slotIndex);
    if (existingIdx >= 0) {
      await _dataRepo.deleteGardenDecor(uid, _decor[existingIdx].id);
      _decor.removeAt(existingIdx);
    }

    final placed = GardenDecor(
      id: _uuid.v4(),
      uid: uid,
      decorItemId: decorItemId,
      slotIndex: slotIndex,
      placedAt: DateTime.now(),
    );
    await _dataRepo.saveGardenDecor(placed);
    _decor = [..._decor, placed];
    notifyListeners();
    await _soundService.play(GardenSoundEffect.placeDecor);
    return null;
  }

  Future<void> removeDecor(String decorId) async {
    final uid = _uid;
    if (uid == null) return;
    final idx = _decor.indexWhere((d) => d.id == decorId);
    if (idx < 0) return;
    final item = _decor[idx];
    await _dataRepo.deleteGardenDecor(uid, decorId);
    _decor.removeAt(idx);
    await _inventoryVm.addItem(item.decorItemId, amount: 1);
    notifyListeners();
    await _soundService.play(GardenSoundEffect.placeDecor);
  }
}
