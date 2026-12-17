import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:studyplan/core/constants/daily_quest_catalog.dart';
import 'package:studyplan/core/constants/plant_catalog.dart';
import 'package:studyplan/data/database/local_database.dart';
import 'package:studyplan/data/models/task_item.dart';
import 'package:studyplan/data/models/user_profile.dart';
import 'package:studyplan/data/repositories/user_data_repository.dart';
import 'package:studyplan/features/daily_quests/viewmodels/daily_quest_viewmodel.dart';
import 'package:studyplan/features/daily_quests/views/daily_quests_screen.dart';
import 'package:studyplan/features/garden/viewmodels/garden_viewmodel.dart';
import 'package:studyplan/features/inventory/viewmodels/inventory_viewmodel.dart';
import 'package:studyplan/features/notes/viewmodels/notes_viewmodel.dart';
import 'package:studyplan/features/profile/viewmodels/profile_viewmodel.dart';
import 'package:studyplan/features/study_goals/viewmodels/study_goals_viewmodel.dart';
import 'package:studyplan/features/tasks/viewmodels/tasks_viewmodel.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DailyQuestViewModel & Daily Reset', () {
    test('Mandatory login quest completes on load, fills inventory on claim, prevents same-day re-claim, and resets next day', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final repo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: repo);
      final inventoryVm = InventoryViewModel(dataRepo: repo);

      var fakeNow = DateTime(2026, 12, 15, 9, 0);
      final questVm = DailyQuestViewModel(
        dataRepo: repo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        nowProvider: () => fakeNow,
      );

      const uid = 'user_quest_1';
      await repo.saveProfile(
        UserProfile(
          uid: uid,
          fullName: 'Rafi Belajar',
          username: 'rafi_b',
          email: 'rafi@gmail.com',
          category: 'Mahasiswa',
          createdAt: fakeNow,
        ),
      );
      await profileVm.loadForUser(uid);
      await inventoryVm.loadForUser(uid);
      await questVm.loadForUser(uid);

      // Mandatory login quest is automatically 1/1 and claimable
      final loginQuest = questVm.mandatoryLoginQuest;
      expect(loginQuest, isNotNull);
      expect(loginQuest!.isMandatory, isTrue);
      expect(loginQuest.isCompleted, isTrue);
      expect(loginQuest.canClaim, isTrue);
      expect(PlantCatalog.findItem(loginQuest.rewardItemId), isNotNull);

      // Claiming mandatory login quest adds reward item to inventory & awards XP
      final dropDay1 =
          await questVm.claimReward(DailyQuestCatalog.mandatoryLoginQuestId);
      expect(dropDay1, isNotNull);
      expect(inventoryVm.quantityOf(dropDay1!.itemId), 1);
      expect(profileVm.profile!.xp, loginQuest.xpReward);
      expect(questVm.mandatoryLoginQuest!.isClaimed, isTrue);
      expect(questVm.mandatoryLoginQuest!.canClaim, isFalse);

      // Duplicate claim on the same day is blocked
      final duplicate =
          await questVm.claimReward(DailyQuestCatalog.mandatoryLoginQuestId);
      expect(duplicate, isNull);
      expect(inventoryVm.quantityOf(dropDay1.itemId), 1);

      // Re-loading session on the same day preserves claimed status
      questVm.clearSession();
      await questVm.loadForUser(uid);
      expect(questVm.mandatoryLoginQuest!.isClaimed, isTrue);
      expect(questVm.activeDateKey, '2026-12-15');

      // Next day ("keesokan harinya") -> quests reset and mandatory login quest is ready again!
      fakeNow = DateTime(2026, 12, 16, 7, 30);
      await questVm.ensureTodayQuests();
      expect(questVm.activeDateKey, '2026-12-16');

      final nextDayLogin = questVm.mandatoryLoginQuest!;
      expect(nextDayLogin.dateKey, '2026-12-16');
      expect(nextDayLogin.isClaimed, isFalse);
      expect(nextDayLogin.canClaim, isTrue);

      final dropDay2 =
          await questVm.claimReward(DailyQuestCatalog.mandatoryLoginQuestId);
      expect(dropDay2, isNotNull);
      expect(
        inventoryVm.items.fold<int>(0, (sum, item) => sum + item.quantity),
        2,
      );

      await db.close();
    });

    test('Activity quests track tasks, focus minutes, garden care, and notes, and reset next day', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final repo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: repo);
      final inventoryVm = InventoryViewModel(dataRepo: repo);

      var fakeNow = DateTime(2026, 12, 15, 10, 0);
      final questVm = DailyQuestViewModel(
        dataRepo: repo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        nowProvider: () => fakeNow,
      );
      final tasksVm = TasksViewModel(
        dataRepo: repo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        dailyQuestVm: questVm,
      );
      final goalsVm = StudyGoalsViewModel(
        dataRepo: repo,
        profileVm: profileVm,
        dailyQuestVm: questVm,
      );
      final gardenVm = GardenViewModel(
        dataRepo: repo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        dailyQuestVm: questVm,
      );
      final notesVm = NotesViewModel(
        dataRepo: repo,
        dailyQuestVm: questVm,
      );

      const uid = 'user_quest_activities';
      await repo.saveProfile(
        UserProfile(
          uid: uid,
          fullName: 'Sari Tekun',
          username: 'sari_t',
          email: 'sari@gmail.com',
          category: 'Pelajar',
          createdAt: fakeNow,
        ),
      );
      await Future.wait([
        profileVm.loadForUser(uid),
        inventoryVm.loadForUser(uid),
        questVm.loadForUser(uid),
        tasksVm.loadForUser(uid),
        goalsVm.loadForUser(uid),
        gardenVm.loadForUser(uid),
        notesVm.loadForUser(uid),
      ]);

      // 1. Claim login quest -> gives a seed into inventory
      final loginDrop =
          await questVm.claimReward(DailyQuestCatalog.mandatoryLoginQuestId);
      expect(loginDrop, isNotNull);
      expect(inventoryVm.quantityOf(loginDrop!.itemId), 1);

      // 2. Plant that seed -> completes garden care quest
      final plantErr = await gardenVm.plantSeed(
        plotIndex: 0,
        seedItemId: loginDrop.itemId,
      );
      expect(plantErr, isNull);
      final gardenQuest =
          questVm.quests.firstWhere((q) => q.questId == 'daily_garden_care');
      expect(gardenQuest.canClaim, isTrue);

      // 3. Complete a task -> completes task quest
      await tasksVm.saveTask(
        title: 'Latihan Soal',
        description: 'Bab 3',
        deadline: fakeNow.add(const Duration(days: 1)),
        priority: TaskPriority.medium,
        category: 'Tugas',
        checklist: const [],
      );
      await tasksVm.toggleTaskCompletion(tasksVm.allTasks.first);
      final taskQuest =
          questVm.quests.firstWhere((q) => q.questId == 'daily_complete_task');
      expect(taskQuest.canClaim, isTrue);

      // 4. Log 10 min then 15 min -> reaches 25/25 focus quest
      await goalsVm.logStudySession(subject: 'Matematika', minutes: 10);
      expect(
        questVm.quests
            .firstWhere((q) => q.questId == 'daily_study_focus')
            .currentCount,
        10,
      );
      expect(
        questVm.quests
            .firstWhere((q) => q.questId == 'daily_study_focus')
            .canClaim,
        isFalse,
      );

      await goalsVm.logStudySession(subject: 'Matematika', minutes: 15);
      expect(
        questVm.quests
            .firstWhere((q) => q.questId == 'daily_study_focus')
            .canClaim,
        isTrue,
      );

      // 5. Save a note -> completes academic activity quest
      await notesVm.saveNote(
        title: 'Ringkasan Kalkulus',
        content: 'Turunan & Integral',
        category: 'Catatan Kuliah',
      );
      expect(
        questVm.quests
            .firstWhere((q) => q.questId == 'daily_academic_activity')
            .canClaim,
        isTrue,
      );

      // Claim all 4 remaining completed quests -> fills inventory
      final drops = await questVm.claimAllAvailable();
      expect(drops.length, 4);
      expect(questVm.claimedCount, 5);
      expect(questVm.claimableCount, 0);

      // Advance to next day -> all 5 quests reset cleanly (only login is 1/1)
      fakeNow = DateTime(2026, 12, 16, 8, 0);
      await questVm.ensureTodayQuests();
      expect(questVm.claimedCount, 0);
      expect(questVm.completedCount, 1);
      expect(questVm.mandatoryLoginQuest!.canClaim, isTrue);
      expect(
        questVm.quests
            .where((q) => q.questId != DailyQuestCatalog.mandatoryLoginQuestId)
            .every((q) => q.currentCount == 0 && !q.isClaimed),
        isTrue,
      );

      await db.close();
    });

    test('Database upgrades from v2 to v3 creating daily_quests table cleanly', () async {
      final tempDir =
          await Directory.systemTemp.createTemp('studyplan_v2_to_v3_');
      final dbPath = '${tempDir.path}${Platform.pathSeparator}v2.db';
      try {
        final legacyDb = await openDatabase(
          dbPath,
          version: 2,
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
                gardenSoundEnabled INTEGER NOT NULL DEFAULT 1,
                statusLabel TEXT NOT NULL DEFAULT 'focus',
                updatedAt TEXT NOT NULL
              )
            ''');
          },
        );
        await legacyDb.close();

        final localDb = LocalDatabase(customPath: dbPath);
        final repo = UserDataRepository(localDb: localDb);
        final rows = await repo.getDailyQuests('u1', '2026-12-15');
        expect(rows, isEmpty);

        await localDb.close();
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('DailyQuestsScreen Widget', () {
    testWidgets('Displays WAJIB login quest and fills inventory when claimed', (
      WidgetTester tester,
    ) async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final repo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: repo);
      final inventoryVm = InventoryViewModel(dataRepo: repo);
      final questVm = DailyQuestViewModel(
        dataRepo: repo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
        nowProvider: () => DateTime(2026, 12, 15, 11, 0),
      );

      const uid = 'widget_quest_user';
      await tester.runAsync(() async {
        await repo.saveProfile(
          UserProfile(
            uid: uid,
            fullName: 'Nadia Siswa',
            username: 'nadia',
            email: 'nadia@gmail.com',
            category: 'Pelajar',
            createdAt: DateTime(2026, 12, 15),
          ),
        );
        await profileVm.loadForUser(uid);
        await inventoryVm.loadForUser(uid);
        await questVm.loadForUser(uid);
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: profileVm),
            ChangeNotifierProvider.value(value: inventoryVm),
            ChangeNotifierProvider.value(value: questVm),
          ],
          child: const MaterialApp(
            home: DailyQuestsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quest Harian'), findsOneWidget);
      expect(find.text('WAJIB'), findsOneWidget);
      expect(find.text('Absen Login Harian'), findsOneWidget);
      expect(find.text('Klaim Hadiah'), findsOneWidget);

      await tester.tap(find.text('Klaim Hadiah'));
      await tester.pumpAndSettle();

      expect(find.text('Hadiah Login Harian!'), findsOneWidget);
      final totalInventory = inventoryVm.items.fold<int>(
        0,
        (sum, e) => sum + e.quantity,
      );
      expect(totalInventory, 1);

      await tester.runAsync(() => db.close());
    });
  });
}
