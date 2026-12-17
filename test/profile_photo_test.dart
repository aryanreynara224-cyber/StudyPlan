import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:studyplan/data/database/local_database.dart';
import 'package:studyplan/data/models/user_profile.dart';
import 'package:studyplan/data/repositories/user_data_repository.dart';
import 'package:studyplan/features/home/viewmodels/home_viewmodel.dart';
import 'package:studyplan/features/home/widgets/hero_greeting_card.dart';
import 'package:studyplan/features/profile/viewmodels/profile_viewmodel.dart';
import 'package:studyplan/shared/widgets/studyplan_avatar.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Profile Photo Persistence & Rendering', () {
    test('ProfileViewModel updates and clears profile photo in SQLite', () async {
      final db = LocalDatabase(customPath: inMemoryDatabasePath);
      final repo = UserDataRepository(localDb: db);
      final profileVm = ProfileViewModel(dataRepo: repo);

      final initial = UserProfile(
        uid: 'u_photo',
        fullName: 'Budi Santoso',
        username: 'budi_s',
        email: 'budi@gmail.com',
        category: 'Mahasiswa',
        createdAt: DateTime(2026, 12, 1),
      );
      await repo.saveProfile(initial);
      await profileVm.loadForUser('u_photo');

      expect(profileVm.profile?.photoUrl, isNull);

      await profileVm.updateProfilePhoto('avatar:sprout');
      expect(profileVm.profile?.photoUrl, 'avatar:sprout');

      final reloadedPreset = await repo.getProfile('u_photo');
      expect(reloadedPreset?.photoUrl, 'avatar:sprout');

      final fakeDataUri =
          'data:image/png;base64,${base64Encode(Uint8List.fromList([137, 80, 78, 71]))}';
      await profileVm.updateProfilePhoto(fakeDataUri);
      expect(profileVm.profile?.photoUrl, fakeDataUri);

      await profileVm.updateProfilePhoto(null);
      expect(profileVm.profile?.photoUrl, isNull);
      final reloadedCleared = await repo.getProfile('u_photo');
      expect(reloadedCleared?.photoUrl, isNull);

      await db.close();
    });

    testWidgets('StudyPlanAvatar renders initials, presets, data URI, and edit badge', (
      WidgetTester tester,
    ) async {
      // 1x1 transparent PNG
      const transparentPngBase64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StudyPlanAvatar(name: 'Alya'),
                StudyPlanAvatar(
                  name: 'Alya',
                  photoUrl: 'avatar:sprout',
                  showEditBadge: true,
                ),
                StudyPlanAvatar(
                  name: 'Alya',
                  photoUrl: 'data:image/png;base64,$transparentPngBase64',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('A'), findsOneWidget);
      expect(find.byIcon(LucideIcons.sprout), findsOneWidget);
      expect(find.byIcon(LucideIcons.camera), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('HeroGreetingCard renders clean bullet next to Level text', (
      WidgetTester tester,
    ) async {
      final profile = UserProfile(
        uid: 'u_hero',
        fullName: 'Citra Dewi',
        username: 'citra',
        email: 'citra@gmail.com',
        category: 'Mahasiswa',
        level: 3,
        xp: 500,
        createdAt: DateTime(2026, 12, 1),
      );
      final summary = HomeSummary(
        greeting: 'Selamat Pagi',
        formattedDate: 'Kamis, 17 Des 2026',
        dueTodayCount: 1,
        activeTaskCount: 2,
        completedTaskCount: 3,
        dailyProgressRatio: 0.6,
        todaySchedules: const [],
        nearestDeadlineTask: null,
        activePlantsCount: 1,
        bloomingPlantsCount: 0,
        plantsNeedingWater: 0,
        quote: 'Tetap semangat!',
        isCompletelyEmpty: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeroGreetingCard(profile: profile, summary: summary),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Level 3 • Mahasiswa'), findsOneWidget);
      expect(find.textContaining('â€¢'), findsNothing);
    });
  });
}

