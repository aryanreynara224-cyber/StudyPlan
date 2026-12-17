import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:studyplan/core/utils/plant_simulation_engine.dart';
import 'package:studyplan/core/utils/validators.dart';
import 'package:studyplan/data/database/local_database.dart';
import 'package:studyplan/data/models/garden_plant.dart';
import 'package:studyplan/data/models/task_item.dart';
import 'package:studyplan/data/repositories/auth_repository.dart';
import 'package:studyplan/data/repositories/user_data_repository.dart';
import 'package:studyplan/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:studyplan/features/inventory/viewmodels/inventory_viewmodel.dart';
import 'package:studyplan/features/profile/viewmodels/profile_viewmodel.dart';
import 'package:studyplan/features/tasks/viewmodels/tasks_viewmodel.dart';
import 'package:studyplan/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Validators - Personal Email Support', () {
    test('Accepts Gmail, Yahoo, Outlook, and general personal emails', () {
      expect(Validators.validateEmail('mahasiswa@gmail.com'), isNull);
      expect(Validators.validateEmail('pelajar@yahoo.co.id'), isNull);
      expect(Validators.validateEmail('pekerja@outlook.com'), isNull);
      expect(Validators.validateEmail('user.name+1@proton.me'), isNull);
    });

    test('Rejects malformed emails', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
    });
  });

  group('Real-Time Plant Simulation Engine', () {
    test('Does not jump straight to bloom on short reopen, wilts after neglect, recovers on care', () {
      final t0 = DateTime(2026, 12, 5, 8, 0);
      final initial = GardenPlant(
        plantId: 'p1',
        uid: 'u1',
        plotIndex: 0,
        speciesId: 'daisy_sunny', // 12h growth, 18h water interval
        name: 'Daisy Mentari',
        plantType: 'flower',
        growthStage: PlantGrowthStage.seed,
        growthProgress: 0.0,
        waterLevel: 100.0,
        health: 100.0,
        plantedAt: t0,
        lastWateredAt: t0,
        lastSimulatedAt: t0,
      );

      // Reopening after 5 minutes should NOT instantly mature the plant
      final after5Min = PlantSimulationEngine.simulateAt(
        initial,
        t0.add(const Duration(minutes: 5)),
      );
      expect(after5Min.growthStage, PlantGrowthStage.seed);
      expect(after5Min.growthProgress, lessThan(0.05));

      // Reopening after 6 hours -> realistic partial growth (~50%) and lower water
      final after6Hours = PlantSimulationEngine.simulateAt(
        after5Min,
        t0.add(const Duration(hours: 6)),
      );
      expect(after6Hours.growthProgress, greaterThan(0.45));
      expect(after6Hours.growthProgress, lessThan(0.60));
      expect(after6Hours.waterLevel, lessThan(80.0));
      expect(after6Hours.isWilted, isFalse);

      // Neglecting for 65 hours without water causes wilting
      final after65Hours = PlantSimulationEngine.simulateAt(
        after6Hours,
        t0.add(const Duration(hours: 65)),
      );
      expect(after65Hours.waterLevel, 0.0);
      expect(after65Hours.isWilted, isTrue);

      // Watering & fertilizing restores water and health
      final watered = PlantSimulationEngine.applyWater(
        after65Hours,
        t0.add(const Duration(hours: 65)),
        waterAmount: 70,
      );
      final fertilized = PlantSimulationEngine.applyFertilizer(
        watered,
        t0.add(const Duration(hours: 65)),
        multiplier: 1.5,
      );
      expect(fertilized.waterLevel, greaterThan(50.0));
      expect(fertilized.isWilted, isFalse);
    });
  });

  group('Multi-User Isolation & Anti-Farming Verification', () {
    test('Account A and Account B stay completely isolated and preserve data across logout/login', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final authRepo = AuthRepository(localDb: db);
      final dataRepo = UserDataRepository(localDb: db);
      final authVm = AuthViewModel(authRepo: authRepo, dataRepo: dataRepo);
      final profileVm = ProfileViewModel(dataRepo: dataRepo);
      final inventoryVm = InventoryViewModel(dataRepo: dataRepo);
      final tasksVm = TasksViewModel(
        dataRepo: dataRepo,
        inventoryVm: inventoryVm,
        profileVm: profileVm,
      );

      // 1. Register Account A (Gmail A)
      final regA = await authVm.registerWithEmail(
        fullName: 'User Alpha',
        username: 'alpha_user',
        email: 'alpha@gmail.com',
        password: 'password123',
        category: 'Mahasiswa',
      );
      expect(regA, isTrue);
      final uidA = authVm.currentUid!;
      await profileVm.loadForUser(uidA);
      await inventoryVm.loadForUser(uidA);
      await tasksVm.loadForUser(uidA);

      // Brand new account A must be completely empty
      expect(profileVm.profile!.xp, 0);
      expect(profileVm.profile!.level, 1);
      expect(profileVm.profile!.dailyStreak, 0);
      expect(tasksVm.allTasks, isEmpty);
      expect(inventoryVm.items, isEmpty);

      // 2. Add a task for Account A and complete it
      await tasksVm.saveTask(
        title: 'Tugas Algoritma',
        description: 'Selesaikan modul 1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.high,
        category: 'Tugas',
        checklist: const [],
      );
      expect(tasksVm.allTasks.length, 1);

      final firstReward = await tasksVm.toggleTaskCompletion(tasksVm.allTasks.first);
      expect(firstReward, isNotNull);
      final xpAfterFirst = profileVm.profile!.xp;
      expect(xpAfterFirst, greaterThan(0));
      expect(inventoryVm.items, isNotEmpty);

      // Uncomplete then re-complete same task -> MUST NOT grant duplicate reward!
      await tasksVm.toggleTaskCompletion(tasksVm.allTasks.first);
      final secondReward =
          await tasksVm.toggleTaskCompletion(tasksVm.allTasks.first);
      expect(secondReward, isNull);
      expect(profileVm.profile!.xp, xpAfterFirst);

      // 3. Logout Account A -> clears state without wiping DB
      tasksVm.clearSession();
      inventoryVm.clearSession();
      profileVm.clearSession();
      await authVm.logout();
      expect(authVm.currentUid, isNull);
      expect(tasksVm.allTasks, isEmpty);

      // 4. Register Account B (Gmail B) -> MUST be completely empty
      final regB = await authVm.registerWithEmail(
        fullName: 'User Beta',
        username: 'beta_user',
        email: 'beta@gmail.com',
        password: 'password123',
        category: 'Pelajar',
      );
      expect(regB, isTrue);
      final uidB = authVm.currentUid!;
      expect(uidB, isNot(uidA));

      await profileVm.loadForUser(uidB);
      await inventoryVm.loadForUser(uidB);
      await tasksVm.loadForUser(uidB);
      expect(profileVm.profile!.xp, 0);
      expect(tasksVm.allTasks, isEmpty);
      expect(inventoryVm.items, isEmpty);

      // 5. Logout B and Login back as Account A -> all Account A data intact!
      tasksVm.clearSession();
      inventoryVm.clearSession();
      profileVm.clearSession();
      await authVm.logout();

      final loginA = await authVm.loginWithEmail(
        email: 'alpha@gmail.com',
        password: 'password123',
      );
      expect(loginA, isTrue);
      expect(authVm.currentUid, uidA);

      await profileVm.loadForUser(uidA);
      await inventoryVm.loadForUser(uidA);
      await tasksVm.loadForUser(uidA);
      expect(profileVm.profile!.xp, xpAfterFirst);
      expect(tasksVm.allTasks.length, 1);
      expect(tasksVm.allTasks.first.title, 'Tugas Algoritma');
      expect(inventoryVm.items, isNotEmpty);

      await db.close();
    });
  });

  testWidgets('StudyPlanApp renders login flow cleanly when unauthenticated', (
    WidgetTester tester,
  ) async {
    final db = LocalDatabase(customPath: inMemoryDatabasePath);
    final authRepo = AuthRepository(localDb: db);
    final dataRepo = UserDataRepository(localDb: db);

    await tester.pumpWidget(
      StudyPlanApp(authRepo: authRepo, dataRepo: dataRepo),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);

    await db.close();
  });

  testWidgets('Authenticated user navigates all 5 tabs with empty state on fresh account', (
    WidgetTester tester,
  ) async {
    final db = LocalDatabase(customPath: inMemoryDatabasePath);
    final authRepo = AuthRepository(localDb: db);
    final dataRepo = UserDataRepository(localDb: db);

    await tester.runAsync(() async {
      await authRepo.registerWithEmail(
        fullName: 'Daffa Study',
        username: 'daffa_s',
        email: 'daffa@gmail.com',
        password: 'password123',
        category: 'Mahasiswa',
      );
    });

    await tester.pumpWidget(
      StudyPlanApp(authRepo: authRepo, dataRepo: dataRepo),
    );

    // Pump 1: let initializeSession() complete and switch to MainShell
    for (int i = 0; i < 4; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      });
    }
    await tester.pump();

    // Home Dashboard shows welcome empty state
    expect(find.text('Dashboard'), findsOneWidget);
    expect(
      find.text('Selamat datang di StudyPlan! Yuk mulai perjalanan produktifmu.'),
      findsOneWidget,
    );

    // Tab 2: Schedule (Academic Planner)
    await tester.tap(find.text('Schedule'));
    await tester.pump();
    expect(find.text('TODAY'), findsOneWidget);

    // Tab 3: Tasks
    await tester.tap(find.text('Tasks'));
    await tester.pump();
    expect(find.text('Daftar Tugas'), findsOneWidget);

    // Tab 4: Garden
    await tester.tap(find.text('Garden'));
    await tester.pump();
    expect(find.text('Rumah Kebun'), findsOneWidget);

    // Tab 5: Profile
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Profil & Statistik'), findsOneWidget);
    expect(find.text('Overall Productivity'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
