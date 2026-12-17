import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/firebase_bootstrap.dart';
import '../database/firestore_schema.dart';
import '../database/local_database.dart';
import '../models/academic_event.dart';
import '../models/achievement_item.dart';
import '../models/daily_quest.dart';
import '../models/garden_decor.dart';
import '../models/garden_plant.dart';
import '../models/inventory_item.dart';
import '../models/reward_drop.dart';
import '../models/schedule_item.dart';
import '../models/study_goal.dart';
import '../models/study_note.dart';
import '../models/study_session.dart';
import '../models/task_item.dart';
import '../models/user_profile.dart';
import '../models/user_settings.dart';

/// UID-isolated offline-first repository.
/// All reads/writes go to SQLite scoped by `uid` and sync to Cloud Firestore
/// under `users/{uid}/...` when Firebase is configured and reachable.
class UserDataRepository {
  UserDataRepository({required LocalDatabase localDb}) : _localDb = localDb;

  final LocalDatabase _localDb;

  bool get _cloudEnabled => FirebaseBootstrap.isFirebaseReady;
  FirebaseFirestore get _fs => FirebaseFirestore.instance;

  void _syncDoc(
    DocumentReference<Map<String, dynamic>> Function(FirebaseFirestore fs)
        refBuilder,
    Map<String, dynamic> data,
  ) {
    if (!_cloudEnabled) return;
    unawaited(() async {
      try {
        await refBuilder(_fs)
            .set(data, SetOptions(merge: true))
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        // Offline persistence in Firestore/SQLite handles retries smoothly
      }
    }());
  }

  void _deleteCloudDoc(
    DocumentReference<Map<String, dynamic>> Function(FirebaseFirestore fs)
        refBuilder,
  ) {
    if (!_cloudEnabled) return;
    unawaited(() async {
      try {
        await refBuilder(_fs).delete().timeout(const Duration(seconds: 3));
      } catch (_) {}
    }());
  }

  // ---------------- PROFILE & SETTINGS ----------------

  Future<UserProfile?> getProfile(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'user_profiles',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = await _localDb.database;
    await db.insert(
      'user_profiles',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.userDoc(fs, profile.uid),
      profile.toMap(),
    );
  }

  Future<UserSettings> getSettings(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'user_settings',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return UserSettings.fromMap(rows.first);
    }
    final fresh = UserSettings(uid: uid, updatedAt: DateTime.now());
    await saveSettings(fresh);
    return fresh;
  }

  Future<void> saveSettings(UserSettings settings) async {
    final db = await _localDb.database;
    await db.insert(
      'user_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.settingsDoc(fs, settings.uid),
      settings.toMap(),
    );
  }

  // ---------------- SCHEDULES ----------------

  Future<List<ScheduleItem>> getSchedules(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'schedules',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'weekday ASC, startMinutes ASC',
    );
    return rows.map(ScheduleItem.fromMap).toList();
  }

  Future<void> saveSchedule(ScheduleItem item) async {
    final db = await _localDb.database;
    await db.insert(
      'schedules',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.schedules(fs, item.uid).doc(item.id),
      item.toMap(),
    );
  }

  Future<void> deleteSchedule(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'schedules',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.schedules(fs, uid).doc(id));
  }

  // ---------------- TASKS ----------------

  Future<List<TaskItem>> getTasks(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'tasks',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'deadline ASC',
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<void> saveTask(TaskItem task) async {
    final db = await _localDb.database;
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.tasks(fs, task.uid).doc(task.id),
      task.toMap(),
    );
  }

  Future<void> deleteTask(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'tasks',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.tasks(fs, uid).doc(id));
  }

  // ---------------- NOTES ----------------

  Future<List<StudyNote>> getNotes(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'notes',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'updatedAt DESC',
    );
    return rows.map(StudyNote.fromMap).toList();
  }

  Future<void> saveNote(StudyNote note) async {
    final db = await _localDb.database;
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (_cloudEnabled) {
      unawaited(() async {
        try {
          await FirestoreSchema.notes(_fs, note.uid)
              .doc(note.id)
              .set(note.copyWith(isSynced: true).toMap())
              .timeout(const Duration(seconds: 3));
          await db.update(
            'notes',
            {'isSynced': 1},
            where: 'id = ? AND uid = ?',
            whereArgs: [note.id, note.uid],
          );
        } catch (_) {}
      }());
    }
  }

  Future<void> deleteNote(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'notes',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.notes(fs, uid).doc(id));
  }

  // ---------------- ACADEMIC EVENTS ----------------

  Future<List<AcademicEvent>> getAcademicEvents(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'academic_events',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'dateTime ASC',
    );
    return rows.map(AcademicEvent.fromMap).toList();
  }

  Future<void> saveAcademicEvent(AcademicEvent event) async {
    final db = await _localDb.database;
    await db.insert(
      'academic_events',
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.academicEvents(fs, event.uid).doc(event.id),
      event.toMap(),
    );
  }

  Future<void> deleteAcademicEvent(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'academic_events',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.academicEvents(fs, uid).doc(id));
  }

  // ---------------- STUDY GOALS & SESSIONS ----------------

  Future<List<StudyGoal>> getStudyGoals(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'study_goals',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'createdAt DESC',
    );
    return rows.map(StudyGoal.fromMap).toList();
  }

  Future<void> saveStudyGoal(StudyGoal goal) async {
    final db = await _localDb.database;
    await db.insert(
      'study_goals',
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.studyGoals(fs, goal.uid).doc(goal.id),
      goal.toMap(),
    );
  }

  Future<void> deleteStudyGoal(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'study_goals',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.studyGoals(fs, uid).doc(id));
  }

  Future<List<StudySession>> getStudySessions(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'study_sessions',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'completedAt DESC',
    );
    return rows.map(StudySession.fromMap).toList();
  }

  Future<void> saveStudySession(StudySession session) async {
    final db = await _localDb.database;
    await db.insert(
      'study_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.studySessions(fs, session.uid).doc(session.id),
      session.toMap(),
    );
  }

  // ---------------- PLANTS & DECOR ----------------

  Future<List<GardenPlant>> getPlants(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'plants',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'plantedAt ASC',
    );
    return rows.map(GardenPlant.fromMap).toList();
  }

  Future<void> savePlant(GardenPlant plant) async {
    final db = await _localDb.database;
    await db.insert(
      'plants',
      plant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.plants(fs, plant.uid).doc(plant.plantId),
      plant.toMap(),
    );
  }

  Future<List<GardenDecor>> getGardenDecor(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'garden_decor',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    return rows.map(GardenDecor.fromMap).toList();
  }

  Future<void> saveGardenDecor(GardenDecor decor) async {
    final db = await _localDb.database;
    await db.insert(
      'garden_decor',
      decor.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.gardenDecor(fs, decor.uid).doc(decor.id),
      decor.toMap(),
    );
  }

  Future<void> deleteGardenDecor(String uid, String id) async {
    final db = await _localDb.database;
    await db.delete(
      'garden_decor',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
    );
    _deleteCloudDoc((fs) => FirestoreSchema.gardenDecor(fs, uid).doc(id));
  }

  // ---------------- INVENTORY, REWARDS & ACHIEVEMENTS ----------------

  Future<List<InventoryItem>> getInventory(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'inventory',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    return rows.map(InventoryItem.fromMap).toList();
  }

  Future<void> saveInventoryItem(InventoryItem item) async {
    final db = await _localDb.database;
    if (item.quantity <= 0) {
      await db.delete(
        'inventory',
        where: 'id = ? AND uid = ?',
        whereArgs: [item.id, item.uid],
      );
      _deleteCloudDoc(
        (fs) => FirestoreSchema.inventory(fs, item.uid).doc(item.id),
      );
    } else {
      await db.insert(
        'inventory',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      _syncDoc(
        (fs) => FirestoreSchema.inventory(fs, item.uid).doc(item.id),
        item.toMap(),
      );
    }
  }

  Future<List<RewardDrop>> getRewards(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'rewards',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'receivedAt DESC',
    );
    return rows.map(RewardDrop.fromMap).toList();
  }

  Future<void> saveReward(RewardDrop reward) async {
    final db = await _localDb.database;
    await db.insert(
      'rewards',
      reward.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.rewards(fs, reward.uid).doc(reward.id),
      reward.toMap(),
    );
  }

  Future<List<UserAchievement>> getAchievements(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'achievements',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    return rows.map(UserAchievement.fromMap).toList();
  }

  Future<void> saveAchievement(UserAchievement achievement) async {
    final db = await _localDb.database;
    await db.insert(
      'achievements',
      achievement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.achievements(fs, achievement.uid).doc(achievement.id),
      achievement.toMap(),
    );
  }

  // ---------------- DAILY QUESTS ----------------

  Future<List<DailyQuest>> getDailyQuests(String uid, String dateKey) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'daily_quests',
      where: 'uid = ? AND dateKey = ?',
      whereArgs: [uid, dateKey],
    );
    return rows.map(DailyQuest.fromMap).toList();
  }

  Future<List<DailyQuest>> getAllDailyQuests(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'daily_quests',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'dateKey DESC',
    );
    return rows.map(DailyQuest.fromMap).toList();
  }

  Future<void> saveDailyQuest(DailyQuest quest) async {
    final db = await _localDb.database;
    await db.insert(
      'daily_quests',
      quest.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncDoc(
      (fs) => FirestoreSchema.dailyQuests(fs, quest.uid).doc(quest.id),
      quest.toMap(),
    );
  }

  // ---------------- CLOUD SYNC, BACKUP & ACCOUNT DELETION ----------------

  /// Pulls any newer cloud records from Firestore into local SQLite without duplicating IDs.
  /// Returns `true` if any cloud records were downloaded.
  Future<bool> pullCloudToLocal(String uid) async {
    if (!_cloudEnabled) return false;
    final db = await _localDb.database;
    var pulledAny = false;

    Future<void> syncCollection(
      String table,
      CollectionReference<Map<String, dynamic>> col, {
      String idColumn = 'id',
    }) async {
      try {
        final snap = await col.get();
        if (snap.docs.isEmpty) return;
        pulledAny = true;
        await db.transaction((txn) async {
          for (final doc in snap.docs) {
            final data = Map<String, dynamic>.from(doc.data());
            data['uid'] = uid;
            data[idColumn] = doc.id;
            await txn.insert(
              table,
              data,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        });
      } catch (_) {}
    }

    Future<void> syncSingleDoc(
      String table,
      DocumentReference<Map<String, dynamic>> ref,
    ) async {
      try {
        final doc = await ref.get();
        if (!doc.exists || doc.data() == null) return;
        pulledAny = true;
        final data = Map<String, dynamic>.from(doc.data()!);
        data['uid'] = uid;
        await db.insert(
          table,
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (_) {}
    }

    try {
      await Future.wait([
        syncSingleDoc('user_profiles', FirestoreSchema.userDoc(_fs, uid)),
        syncSingleDoc('user_settings', FirestoreSchema.settingsDoc(_fs, uid)),
        syncCollection('schedules', FirestoreSchema.schedules(_fs, uid)),
        syncCollection('tasks', FirestoreSchema.tasks(_fs, uid)),
        syncCollection('notes', FirestoreSchema.notes(_fs, uid)),
        syncCollection(
          'academic_events',
          FirestoreSchema.academicEvents(_fs, uid),
        ),
        syncCollection('study_goals', FirestoreSchema.studyGoals(_fs, uid)),
        syncCollection(
          'study_sessions',
          FirestoreSchema.studySessions(_fs, uid),
        ),
        syncCollection(
          'plants',
          FirestoreSchema.plants(_fs, uid),
          idColumn: 'plantId',
        ),
        syncCollection('garden_decor', FirestoreSchema.gardenDecor(_fs, uid)),
        syncCollection('inventory', FirestoreSchema.inventory(_fs, uid)),
        syncCollection('rewards', FirestoreSchema.rewards(_fs, uid)),
        syncCollection('achievements', FirestoreSchema.achievements(_fs, uid)),
        syncCollection('daily_quests', FirestoreSchema.dailyQuests(_fs, uid)),
      ]).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Offline or slow network: proceed with local SQLite data immediately.
    }
    return pulledAny;
  }

  Future<Map<String, dynamic>> exportAllUserData(String uid) async {
    final profile = await getProfile(uid);
    final settings = await getSettings(uid);
    final schedules = await getSchedules(uid);
    final tasks = await getTasks(uid);
    final notes = await getNotes(uid);
    final events = await getAcademicEvents(uid);
    final goals = await getStudyGoals(uid);
    final sessions = await getStudySessions(uid);
    final plants = await getPlants(uid);
    final decor = await getGardenDecor(uid);
    final inventory = await getInventory(uid);
    final rewards = await getRewards(uid);
    final achievements = await getAchievements(uid);
    final dailyQuests = await getAllDailyQuests(uid);

    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'uid': uid,
      'profile': profile?.toMap(),
      'settings': settings.toMap(),
      'schedules': schedules.map((e) => e.toMap()).toList(),
      'tasks': tasks.map((e) => e.toMap()).toList(),
      'notes': notes.map((e) => e.toMap()).toList(),
      'academic_events': events.map((e) => e.toMap()).toList(),
      'study_goals': goals.map((e) => e.toMap()).toList(),
      'study_sessions': sessions.map((e) => e.toMap()).toList(),
      'plants': plants.map((e) => e.toMap()).toList(),
      'garden_decor': decor.map((e) => e.toMap()).toList(),
      'inventory': inventory.map((e) => e.toMap()).toList(),
      'rewards': rewards.map((e) => e.toMap()).toList(),
      'achievements': achievements.map((e) => e.toMap()).toList(),
      'daily_quests': dailyQuests.map((e) => e.toMap()).toList(),
    };
  }

  Future<void> importUserData(String uid, Map<String, dynamic> data) async {
    if (data['schedules'] is List) {
      for (final raw in data['schedules'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveSchedule(ScheduleItem.fromMap(m));
      }
    }
    if (data['tasks'] is List) {
      for (final raw in data['tasks'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveTask(TaskItem.fromMap(m));
      }
    }
    if (data['notes'] is List) {
      for (final raw in data['notes'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveNote(StudyNote.fromMap(m));
      }
    }
    if (data['academic_events'] is List) {
      for (final raw in data['academic_events'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveAcademicEvent(AcademicEvent.fromMap(m));
      }
    }
    if (data['study_goals'] is List) {
      for (final raw in data['study_goals'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveStudyGoal(StudyGoal.fromMap(m));
      }
    }
    if (data['plants'] is List) {
      for (final raw in data['plants'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await savePlant(GardenPlant.fromMap(m));
      }
    }
    if (data['inventory'] is List) {
      for (final raw in data['inventory'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveInventoryItem(InventoryItem.fromMap(m));
      }
    }
    if (data['daily_quests'] is List) {
      for (final raw in data['daily_quests'] as List) {
        final m = Map<String, dynamic>.from(raw as Map)..['uid'] = uid;
        await saveDailyQuest(DailyQuest.fromMap(m));
      }
    }
  }

  Future<void> deleteAllAccountData(String uid) async {
    if (_cloudEnabled) {
      final collections = [
        FirestoreSchema.schedules(_fs, uid),
        FirestoreSchema.tasks(_fs, uid),
        FirestoreSchema.notes(_fs, uid),
        FirestoreSchema.academicEvents(_fs, uid),
        FirestoreSchema.studyGoals(_fs, uid),
        FirestoreSchema.studySessions(_fs, uid),
        FirestoreSchema.plants(_fs, uid),
        FirestoreSchema.gardenDecor(_fs, uid),
        FirestoreSchema.inventory(_fs, uid),
        FirestoreSchema.rewards(_fs, uid),
        FirestoreSchema.achievements(_fs, uid),
        FirestoreSchema.dailyQuests(_fs, uid),
      ];
      for (final col in collections) {
        try {
          final snap = await col.get();
          for (final doc in snap.docs) {
            await doc.reference.delete();
          }
        } catch (_) {}
      }
      try {
        await FirestoreSchema.settingsDoc(_fs, uid).delete();
        await FirestoreSchema.userDoc(_fs, uid).delete();
      } catch (_) {}
    }
    await _localDb.deleteAllDataForUser(uid);
  }
}
