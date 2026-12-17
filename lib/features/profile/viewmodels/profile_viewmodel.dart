import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/achievement_catalog.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/garden_sound_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/achievement_item.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/user_data_repository.dart';

class LevelUpEvent {
  const LevelUpEvent({required this.newLevel, required this.unlockedPlots});
  final int newLevel;
  final int unlockedPlots;
}

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required UserDataRepository dataRepo})
      : _dataRepo = dataRepo,
        _backupService = BackupService(dataRepo);

  final UserDataRepository _dataRepo;
  final BackupService _backupService;
  final _uuid = const Uuid();

  UserProfile? _profile;
  UserSettings? _settings;
  List<UserAchievement> _achievements = [];
  LevelUpEvent? _pendingLevelUp;
  bool _isLoading = false;

  UserProfile? get profile => _profile;
  UserSettings? get settings => _settings;
  List<UserAchievement> get achievements => _achievements;
  LevelUpEvent? get pendingLevelUp => _pendingLevelUp;
  bool get isLoading => _isLoading;

  ThemeMode get themeMode => _settings?.themeMode ?? ThemeMode.light;
  bool get use24HourFormat => _settings?.use24HourFormat ?? true;
  bool get gardenSoundEnabled => _settings?.gardenSoundEnabled ?? true;

  Future<void> loadForUser(String uid) async {
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _dataRepo.getProfile(uid),
      _dataRepo.getSettings(uid),
      _dataRepo.getAchievements(uid),
    ]);
    _profile = results[0] as UserProfile?;
    _settings = results[1] as UserSettings?;
    _achievements = results[2] as List<UserAchievement>;

    if (_settings != null) {
      GardenSoundService.instance.setEnabled(_settings!.gardenSoundEnabled);
      unawaited(NotificationService.instance.scheduleDailyStudyReminder(_settings!));
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearSession() {
    _profile = null;
    _settings = null;
    _achievements = [];
    _pendingLevelUp = null;
    GardenSoundService.instance.setEnabled(true);
    notifyListeners();
  }

  void consumeLevelUpEvent() {
    _pendingLevelUp = null;
    notifyListeners();
  }

  /// Awards XP, updates valid productive daily/weekly streak (never on plain app open),
  /// and unlocks extra free garden plots as level increases.
  Future<UserProfile?> recordProductiveActivity({
    required int xpDelta,
    bool countsForStreak = true,
    int harvestedIncrement = 0,
  }) async {
    final current = _profile;
    if (current == null) return null;

    final now = DateTime.now();
    final todayKey = DateTimeUtils.dateKey(now);
    final yesterdayKey =
        DateTimeUtils.dateKey(now.subtract(const Duration(days: 1)));

    int dailyStreak = current.dailyStreak;
    int weeklyStreak = current.weeklyStreak;
    String? lastKey = current.lastProductiveDateKey;

    if (countsForStreak && lastKey != todayKey) {
      if (lastKey == yesterdayKey) {
        dailyStreak += 1;
      } else {
        dailyStreak = 1;
      }
      if (dailyStreak % 7 == 0) {
        weeklyStreak += 1;
      }
      lastKey = todayKey;
    }

    final newXp = (current.xp + xpDelta).clamp(0, 9999999);
    final newLevel = UserProfile.calculateLevelFromXp(newXp);
    // Unlock extra garden plots up to 12 purely via level progression (100% free)
    final earnedPlots = (6 + (newLevel - 1)).clamp(6, 12);

    final updated = current.copyWith(
      xp: newXp,
      level: newLevel,
      dailyStreak: dailyStreak,
      weeklyStreak: weeklyStreak,
      lastProductiveDateKey: lastKey,
      unlockedPlots: earnedPlots > current.unlockedPlots
          ? earnedPlots
          : current.unlockedPlots,
      harvestedCount: current.harvestedCount + harvestedIncrement,
    );

    await _dataRepo.saveProfile(updated);
    _profile = updated;

    if (newLevel > current.level) {
      _pendingLevelUp = LevelUpEvent(
        newLevel: newLevel,
        unlockedPlots: updated.unlockedPlots,
      );
    }

    // Check streak achievements automatically
    if (dailyStreak >= 3) {
      await unlockAchievement('streak_3');
    }
    if (dailyStreak >= 7) {
      await unlockAchievement('streak_7');
    }

    notifyListeners();
    return updated;
  }

  Future<bool> unlockAchievement(String achievementId) async {
    final current = _profile;
    if (current == null) return false;
    final already =
        _achievements.any((a) => a.achievementId == achievementId);
    if (already) return false;

    final item = UserAchievement(
      id: _uuid.v4(),
      uid: current.uid,
      achievementId: achievementId,
      unlockedAt: DateTime.now(),
    );
    await _dataRepo.saveAchievement(item);
    _achievements = [..._achievements, item];

    final def = AchievementCatalog.all
        .where((e) => e.id == achievementId)
        .firstOrNull;
    if (def != null && def.xpReward > 0) {
      final newXp = current.xp + def.xpReward;
      final newLevel = UserProfile.calculateLevelFromXp(newXp);
      final updated = current.copyWith(xp: newXp, level: newLevel);
      await _dataRepo.saveProfile(updated);
      _profile = updated;
    }

    if (_settings?.notifyStreakReward ?? true) {
      unawaited(
        NotificationService.instance.showInstant(
          title: 'Pencapaian Terbuka!',
          body: def?.title ?? 'Kamu membuka badge baru di StudyPlan!',
        ),
      );
    }

    notifyListeners();
    return true;
  }

  Future<void> updateProfileInfo({
    required String fullName,
    required String username,
    required String category,
    String? photoUrl,
    bool clearPhotoUrl = false,
  }) async {
    if (_profile == null) return;
    final updated = _profile!.copyWith(
      fullName: fullName.trim(),
      username: username.trim(),
      category: category,
      photoUrl: photoUrl,
      clearPhotoUrl: clearPhotoUrl,
    );
    await _dataRepo.saveProfile(updated);
    _profile = updated;
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String? photoUrl) async {
    if (_profile == null) return;
    final trimmed = photoUrl?.trim();
    final updated = (trimmed == null || trimmed.isEmpty)
        ? _profile!.copyWith(clearPhotoUrl: true)
        : _profile!.copyWith(photoUrl: trimmed);
    await _dataRepo.saveProfile(updated);
    _profile = updated;
    notifyListeners();
  }

  Future<void> updateSettings(UserSettings next) async {
    final stamped = next.copyWith(updatedAt: DateTime.now());
    await _dataRepo.saveSettings(stamped);
    _settings = stamped;
    GardenSoundService.instance.setEnabled(stamped.gardenSoundEnabled);
    unawaited(NotificationService.instance.scheduleDailyStudyReminder(stamped));
    notifyListeners();
  }

  Future<void> setGardenSoundEnabled(bool enabled) async {
    final current = _settings;
    if (current == null) {
      GardenSoundService.instance.setEnabled(enabled);
      return;
    }
    await updateSettings(current.copyWith(gardenSoundEnabled: enabled));
  }

  Future<String> exportBackupJson() async {
    final uid = _profile?.uid;
    if (uid == null) throw Exception('Pengguna belum login.');
    return _backupService.exportUserBackupJson(uid);
  }

  Future<void> restoreBackupJson(String jsonContent) async {
    final uid = _profile?.uid;
    if (uid == null) throw Exception('Pengguna belum login.');
    await _backupService.restoreUserBackupJson(uid, jsonContent);
  }
}
