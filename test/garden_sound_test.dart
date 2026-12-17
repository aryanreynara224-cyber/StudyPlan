import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:studyplan/core/services/garden_sound_service.dart';
import 'package:studyplan/data/database/local_database.dart';
import 'package:studyplan/data/models/garden_plant.dart';
import 'package:studyplan/data/models/user_profile.dart';
import 'package:studyplan/data/models/user_settings.dart';
import 'package:studyplan/data/repositories/user_data_repository.dart';
import 'package:studyplan/features/garden/viewmodels/garden_viewmodel.dart';
import 'package:studyplan/features/inventory/viewmodels/inventory_viewmodel.dart';
import 'package:studyplan/features/profile/viewmodels/profile_viewmodel.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('GardenSoundService', () {
    test('plays when enabled and skips when disabled', () async {
      final played = <GardenSoundEffect>[];
      final service = GardenSoundService(
        customPlayer: (effect) async {
          played.add(effect);
        },
      );

      expect(service.isEnabled, isTrue);
      await service.play(GardenSoundEffect.plantSeed);
      expect(played, [GardenSoundEffect.plantSeed]);

      service.setEnabled(false);
      await service.play(GardenSoundEffect.waterPlant);
      expect(played, [GardenSoundEffect.plantSeed]);

      service.setEnabled(true);
      await service.play(GardenSoundEffect.harvestPlant);
      expect(
        played,
        [GardenSoundEffect.plantSeed, GardenSoundEffect.harvestPlant],
      );
    });
  });

  group('UserSettings & Database Migration', () {
    test('gardenSoundEnabled defaults to true and serializes cleanly', () {
      final settings = UserSettings(uid: 'u1', updatedAt: DateTime(2026));
      expect(settings.gardenSoundEnabled, isTrue);

      final map = settings.toMap();
      expect(map['gardenSoundEnabled'], 1);

      final restored = UserSettings.fromMap(map);
      expect(restored.gardenSoundEnabled, isTrue);

      final muted = UserSettings.fromMap(
        settings.copyWith(gardenSoundEnabled: false).toMap(),
      );
      expect(muted.gardenSoundEnabled, isFalse);
    });

    test('upgrades v1 user_settings table to v2 with gardenSoundEnabled column', () async {
      final tempDir = await Directory.systemTemp.createTemp('studyplan_v1_test_');
      final dbPath = '${tempDir.path}${Platform.pathSeparator}legacy.db';
      try {
        // Create a v1 database without gardenSoundEnabled
        final legacyDb = await openDatabase(
          dbPath,
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
              CREATE TABLE user_settings (
                uid TEXT PRIMARY KEY,
                themeMode TEXT NOT NULL,
                use24HourFormat INTEGER NOT NULL DEFAULT 1,
                notifySchedule INTEGER NOT NULL DEFAULT 1,
                notifyTaskDeadline INTEGER NOT NULL DEFAULT 1,
                notifyStudyGoal INTEGER NOT NULL DEFAULT 1,
                notifyPlantWater INTEGER NOT NULL DEFAULT 1,
                notifyPlantWilt INTEGER NOT NULL DEFAULT 1,
                notifyStreakReward INTEGER NOT NULL DEFAULT 1,
                statusLabel TEXT NOT NULL DEFAULT 'focus',
                updatedAt TEXT NOT NULL
              )
            ''');
            await db.insert('user_settings', {
              'uid': 'u_legacy',
              'themeMode': 'light',
              'updatedAt': DateTime(2026).toIso8601String(),
            });
          },
        );
        await legacyDb.close();

        final localDb = LocalDatabase(customPath: dbPath);
        final repo = UserDataRepository(localDb: localDb);
        final loaded = await repo.getSettings('u_legacy');
        expect(loaded.gardenSoundEnabled, isTrue);

        await repo.saveSettings(loaded.copyWith(gardenSoundEnabled: false));
        final reloaded = await repo.getSettings('u_legacy');
        expect(reloaded.gardenSoundEnabled, isFalse);

        await localDb.close();
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('GardenViewModel Sound Effects', () {
    test('triggers appropriate sound effect for each garden activity', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final dataRepo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: dataRepo);
      final inventoryVm = InventoryViewModel(dataRepo: dataRepo);
      final played = <GardenSoundEffect>[];
      final soundService = GardenSoundService(
        customPlayer: (effect) async {
          played.add(effect);
        },
      );
      final gardenVm = GardenViewModel(
        dataRepo: dataRepo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        soundService: soundService,
      );

      const uid = 'user_garden_sfx';
      await dataRepo.saveProfile(
        UserProfile(
          uid: uid,
          fullName: 'Tester',
          username: 'tester',
          email: 'tester@example.com',
          category: 'Mahasiswa',
          createdAt: DateTime(2026),
        ),
      );
      await profileVm.loadForUser(uid);
      await inventoryVm.loadForUser(uid);
      await gardenVm.loadForUser(uid);

      // Failed plant without seed should not play sound
      final noSeedErr = await gardenVm.plantSeed(
        plotIndex: 0,
        seedItemId: 'seed_daisy_sunny',
      );
      expect(noSeedErr, isNotNull);
      expect(played, isEmpty);

      // Grant items to inventory
      await inventoryVm.addItem('seed_daisy_sunny', amount: 1);
      await inventoryVm.addItem('tool_watering_basic', amount: 1);
      await inventoryVm.addItem('fert_organic', amount: 1);
      await inventoryVm.addItem('pot_ceramic_white', amount: 1);
      await inventoryVm.addItem('decor_stone_lantern', amount: 1);

      // 1. Plant seed
      final plantErr = await gardenVm.plantSeed(
        plotIndex: 0,
        seedItemId: 'seed_daisy_sunny',
      );
      expect(plantErr, isNull);
      expect(played.last, GardenSoundEffect.plantSeed);

      final planted = gardenVm.activePlants.single;

      // 2. Water plant
      final waterErr = await gardenVm.waterPlant(
        planted.plantId,
        wateringToolId: 'tool_watering_basic',
      );
      expect(waterErr, isNull);
      expect(played.last, GardenSoundEffect.waterPlant);

      // 3. Fertilize plant
      final fertErr = await gardenVm.fertilizePlant(
        planted.plantId,
        'fert_organic',
      );
      expect(fertErr, isNull);
      expect(played.last, GardenSoundEffect.fertilizePlant);

      // 4. Change pot
      final potErr = await gardenVm.changePot(
        planted.plantId,
        'pot_ceramic_white',
      );
      expect(potErr, isNull);
      expect(played.last, GardenSoundEffect.changePot);

      // 5. Place & remove decor
      final decorErr = await gardenVm.placeDecor(
        decorItemId: 'decor_stone_lantern',
        slotIndex: 0,
      );
      expect(decorErr, isNull);
      expect(played.last, GardenSoundEffect.placeDecor);

      final decorId = gardenVm.decor.single.id;
      await gardenVm.removeDecor(decorId);
      expect(played.last, GardenSoundEffect.placeDecor);

      // 6. Plant growth on simulateNow() -> sprout stage
      played.clear();
      final currentPlant = gardenVm.activePlants.single;
      final twoHoursAgo = DateTime.now().subtract(const Duration(hours: 2));
      await dataRepo.savePlant(
        currentPlant.copyWith(
          lastWateredAt: twoHoursAgo,
          lastSimulatedAt: twoHoursAgo,
        ),
      );
      await gardenVm.loadForUser(uid);
      // After loading with 2h elapsed, let's simulate an additional stage jump cleanly
      final loadedPlant = gardenVm.activePlants.single;
      // Set back lastSimulatedAt by 5 hours in memory via reload so simulateNow() advances stage
      await dataRepo.savePlant(
        GardenPlant(
          plantId: loadedPlant.plantId,
          uid: uid,
          plotIndex: 0,
          speciesId: 'daisy_sunny',
          name: loadedPlant.name,
          plantType: loadedPlant.plantType,
          growthStage: PlantGrowthStage.seed,
          growthProgress: 0.0,
          waterLevel: 100.0,
          health: 100.0,
          plantedAt: DateTime.now().subtract(const Duration(hours: 4)),
          lastWateredAt: DateTime.now().subtract(const Duration(hours: 4)),
          lastSimulatedAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
      );
      // Reload without running simulateAt? Instead test bloom & grow directly:
      // Actually loadForUser runs simulateAt, so let's test simulateNow by waiting or checking loadForUser doesn't play,
      // and let's test harvestPlant & plantGrow/plantBloom using a plant already close to next stage.
      // Put a plant at seed (0.119) simulated 2 minutes ago so simulateNow() crosses 0.12 -> sprout!
      final justBeforeSprout = DateTime.now().subtract(const Duration(minutes: 2));
      await dataRepo.savePlant(
        GardenPlant(
          plantId: loadedPlant.plantId,
          uid: uid,
          plotIndex: 0,
          speciesId: 'daisy_sunny',
          name: loadedPlant.name,
          plantType: loadedPlant.plantType,
          growthStage: PlantGrowthStage.seed,
          growthProgress: 0.119,
          waterLevel: 100.0,
          health: 100.0,
          plantedAt: justBeforeSprout,
          lastWateredAt: justBeforeSprout,
          lastSimulatedAt: justBeforeSprout,
        ),
      );
      // Set GardenViewModel's plant via loadForUser when lastSimulatedAt is DateTime.now() + 1s?
      // Better: save at now, wait? No, save with lastSimulatedAt = 30s ago? loadForUser simulates immediately.
      // Instead, let's test bloom transition and harvest!
      final readyNow = DateTime.now();
      await dataRepo.savePlant(
        GardenPlant(
          plantId: loadedPlant.plantId,
          uid: uid,
          plotIndex: 0,
          speciesId: 'daisy_sunny',
          name: loadedPlant.name,
          plantType: loadedPlant.plantType,
          growthStage: PlantGrowthStage.bloom,
          growthProgress: 1.0,
          waterLevel: 100.0,
          health: 100.0,
          plantedAt: readyNow.subtract(const Duration(hours: 12)),
          lastWateredAt: readyNow,
          lastSimulatedAt: readyNow,
        ),
      );
      await gardenVm.loadForUser(uid);
      final xp = await gardenVm.harvestPlant(loadedPlant.plantId);
      expect(xp, isNotNull);
      expect(played, [GardenSoundEffect.harvestPlant]);

      await db.close();
    });

    test('simulateNow plays plantGrow and plantBloom when stage advances', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final dataRepo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: dataRepo);
      final inventoryVm = InventoryViewModel(dataRepo: dataRepo);
      final played = <GardenSoundEffect>[];
      final soundService = GardenSoundService(
        customPlayer: (effect) async {
          played.add(effect);
        },
      );
      final gardenVm = GardenViewModel(
        dataRepo: dataRepo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        soundService: soundService,
      );

      const uid = 'user_grow_sfx';
      await dataRepo.saveProfile(
        UserProfile(
          uid: uid,
          fullName: 'Grow Tester',
          username: 'grow',
          email: 'grow@example.com',
          category: 'Mahasiswa',
          createdAt: DateTime(2026),
        ),
      );
      await profileVm.loadForUser(uid);

      // Save plant with future lastSimulatedAt? No, let's use a 10ms real wait with 0.1199 progress!
      // At 12h growthDuration (43,200s), 10ms = 0.00000023 progress, too small.
      // Instead, in waterPlant / fertilizePlant, wait: in loadForUser, it simulates up to now.
      // If we want simulateNow() to see elapsed time without sleeping, we can call loadForUser when
      // lastSimulatedAt is slightly in the future? No, simulateAt checks `if (!now.isAfter(plant.lastSimulatedAt))`.
      // Let's check: if `fertilizerMultiplier` is 1000? No, let's keep test real and fast!
      // Actually, we can save a plant with progress = 0.11999 and `lastSimulatedAt = now - 500ms`? Wait:
      // 0.5s / 43200s = 0.0000115! So progress = 0.11999 + 0.0000115 = 0.1200015 >= 0.12 (sprout)!
      //Wait: loadForUser uses its own `now`, and if we call `loadForUser` BEFORE saving? No, `loadForUser` reads DB.
      // What if `lastSimulatedAt` is 200ms in the future relative to `loadForUser` (so `loadForUser` skips simulation),
      // and then we wait 300ms and call `simulateNow()` with progress = 0.119999?
      // Even better: 500ms / 43200s = 1.15e-5. Wait 300ms -> 0.1s elapsed = 2.3e-6!
      // Let's test `0.119999` with 250ms in future, sleep 400ms -> elapsed ~150ms -> delta ~3.4e-6 -> 0.1200024 >= 0.12!
      final slightlyFuture = DateTime.now().add(const Duration(milliseconds: 200));
      await dataRepo.savePlant(
        GardenPlant(
          plantId: 'p_grow',
          uid: uid,
          plotIndex: 0,
          speciesId: 'daisy_sunny',
          name: 'Daisy Mentari',
          plantType: 'flower',
          growthStage: PlantGrowthStage.seed,
          growthProgress: 0.11999,
          waterLevel: 100.0,
          health: 100.0,
          plantedAt: slightlyFuture.subtract(const Duration(hours: 1)),
          lastWateredAt: slightlyFuture,
          lastSimulatedAt: slightlyFuture,
        ),
      );
      await gardenVm.loadForUser(uid);
      expect(gardenVm.activePlants.single.growthStage, PlantGrowthStage.seed);
      expect(played, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 1350));
      await gardenVm.simulateNow();
      expect(gardenVm.activePlants.single.growthStage, PlantGrowthStage.sprout);
      expect(played, [GardenSoundEffect.plantGrow]);

      // Now test bloom transition
      played.clear();
      final slightlyFuture2 = DateTime.now().add(const Duration(milliseconds: 200));
      await dataRepo.savePlant(
        GardenPlant(
          plantId: 'p_grow',
          uid: uid,
          plotIndex: 0,
          speciesId: 'daisy_sunny',
          name: 'Daisy Mentari',
          plantType: 'flower',
          growthStage: PlantGrowthStage.mature,
          growthProgress: 0.99999,
          waterLevel: 100.0,
          health: 100.0,
          plantedAt: slightlyFuture2.subtract(const Duration(hours: 12)),
          lastWateredAt: slightlyFuture2,
          lastSimulatedAt: slightlyFuture2,
        ),
      );
      await gardenVm.loadForUser(uid);
      expect(gardenVm.activePlants.single.growthStage, PlantGrowthStage.mature);

      await Future<void>.delayed(const Duration(milliseconds: 1350));
      await gardenVm.simulateNow();
      expect(gardenVm.activePlants.single.growthStage, PlantGrowthStage.bloom);
      expect(played, [GardenSoundEffect.plantBloom]);

      await db.close();
    });
  });
}
