import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase({String? customPath}) : _customPath = customPath;

  final String? _customPath;
  Database? _db;
  Future<Database>? _openingDb;

  Future<Database> get database {
    if (_db != null) return Future.value(_db!);
    return _openingDb ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    try {
      final dbPath =
          _customPath ?? p.join(await getDatabasesPath(), 'studyplan_v1.db');
      final db = await openDatabase(
        dbPath,
        version: 3,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
      _db = db;
      return db;
    } finally {
      _openingDb = null;
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE user_settings ADD COLUMN gardenSoundEnabled INTEGER NOT NULL DEFAULT 1',
      );
    }
    if (oldVersion < 3) {
      await _createDailyQuestsTable(db);
    }
  }

  Future<void> _createDailyQuestsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_quests (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        questId TEXT NOT NULL,
        dateKey TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        questType TEXT NOT NULL,
        targetCount INTEGER NOT NULL,
        currentCount INTEGER NOT NULL DEFAULT 0,
        rewardItemId TEXT NOT NULL,
        rewardQuantity INTEGER NOT NULL DEFAULT 1,
        xpReward INTEGER NOT NULL DEFAULT 25,
        isMandatory INTEGER NOT NULL DEFAULT 0,
        isClaimed INTEGER NOT NULL DEFAULT 0,
        claimedAt TEXT,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_daily_quests_uid_date ON daily_quests(uid, dateKey)',
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE local_auth_accounts (
        uid TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        passwordHash TEXT NOT NULL,
        salt TEXT NOT NULL,
        emailVerified INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_profiles (
        uid TEXT PRIMARY KEY,
        fullName TEXT NOT NULL,
        username TEXT NOT NULL,
        email TEXT NOT NULL,
        photoUrl TEXT,
        category TEXT NOT NULL,
        xp INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        dailyStreak INTEGER NOT NULL DEFAULT 0,
        weeklyStreak INTEGER NOT NULL DEFAULT 0,
        lastProductiveDateKey TEXT,
        unlockedPlots INTEGER NOT NULL DEFAULT 6,
        harvestedCount INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE schedules (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        subjectName TEXT NOT NULL,
        instructorName TEXT NOT NULL,
        room TEXT NOT NULL,
        weekday INTEGER NOT NULL,
        startMinutes INTEGER NOT NULL,
        endMinutes INTEGER NOT NULL,
        category TEXT NOT NULL,
        colorHex INTEGER NOT NULL,
        statusByDateJson TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_schedules_uid ON schedules(uid)');

    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        priority TEXT NOT NULL,
        category TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        completedAt TEXT,
        rewardClaimed INTEGER NOT NULL DEFAULT 0,
        checklistJson TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_tasks_uid ON tasks(uid)');

    await db.execute('''
      CREATE TABLE notes (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        category TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('CREATE INDEX idx_notes_uid ON notes(uid)');

    await db.execute('''
      CREATE TABLE academic_events (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        dateTime TEXT NOT NULL,
        eventType TEXT NOT NULL,
        colorHex INTEGER NOT NULL,
        isImportant INTEGER NOT NULL DEFAULT 0,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_events_uid ON academic_events(uid)');

    await db.execute('''
      CREATE TABLE study_goals (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        targetMinutes INTEGER NOT NULL,
        loggedMinutes INTEGER NOT NULL,
        isWeekly INTEGER NOT NULL DEFAULT 0,
        periodKey TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_goals_uid ON study_goals(uid)');

    await db.execute('''
      CREATE TABLE study_sessions (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        goalId TEXT,
        subject TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        xpEarned INTEGER NOT NULL,
        completedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_sessions_uid ON study_sessions(uid)');

    await db.execute('''
      CREATE TABLE plants (
        plantId TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        plotIndex INTEGER NOT NULL,
        speciesId TEXT NOT NULL,
        name TEXT NOT NULL,
        plantType TEXT NOT NULL,
        growthStage TEXT NOT NULL,
        growthProgress REAL NOT NULL,
        waterLevel REAL NOT NULL,
        health REAL NOT NULL,
        plantedAt TEXT NOT NULL,
        lastWateredAt TEXT NOT NULL,
        lastSimulatedAt TEXT NOT NULL,
        fertilizedUntil TEXT,
        fertilizerMultiplier REAL NOT NULL DEFAULT 1.0,
        potItemId TEXT NOT NULL,
        isWilted INTEGER NOT NULL DEFAULT 0,
        isHarvested INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('CREATE INDEX idx_plants_uid ON plants(uid)');

    await db.execute('''
      CREATE TABLE garden_decor (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        decorItemId TEXT NOT NULL,
        slotIndex INTEGER NOT NULL,
        placedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_decor_uid ON garden_decor(uid)');

    await db.execute('''
      CREATE TABLE inventory (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        itemId TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_inventory_uid ON inventory(uid)');

    await db.execute('''
      CREATE TABLE rewards (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        itemId TEXT NOT NULL,
        rarity TEXT NOT NULL,
        xpGained INTEGER NOT NULL,
        sourceTaskId TEXT NOT NULL,
        receivedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_rewards_uid ON rewards(uid)');

    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        achievementId TEXT NOT NULL,
        unlockedAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_achievements_uid ON achievements(uid)');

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

    await _createDailyQuestsTable(db);
  }

  /// Permanently deletes all local data belonging to [uid].
  /// Only invoked when the user explicitly chooses "Hapus Akun & Data", NEVER on logout.
  Future<void> deleteAllDataForUser(String uid) async {
    final db = await database;
    await db.transaction((txn) async {
      const tables = [
        'schedules',
        'tasks',
        'notes',
        'academic_events',
        'study_goals',
        'study_sessions',
        'plants',
        'garden_decor',
        'inventory',
        'rewards',
        'achievements',
        'daily_quests',
        'user_settings',
        'user_profiles',
        'local_auth_accounts',
      ];
      for (final table in tables) {
        await txn.delete(table, where: 'uid = ?', whereArgs: [uid]);
      }
    });
  }
}
