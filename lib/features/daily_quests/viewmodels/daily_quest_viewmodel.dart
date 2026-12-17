import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/daily_quest.dart';
import '../../../data/models/reward_drop.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

class DailyQuestViewModel extends ChangeNotifier {
  DailyQuestViewModel({
    required UserDataRepository dataRepo,
    required InventoryViewModel inventoryVm,
    required ProfileViewModel profileVm,
    DateTime Function()? nowProvider,
  })  : _dataRepo = dataRepo,
        _inventoryVm = inventoryVm,
        _profileVm = profileVm,
        _nowProvider = nowProvider ?? DateTime.now;

  final UserDataRepository _dataRepo;
  final InventoryViewModel _inventoryVm;
  final ProfileViewModel _profileVm;
  final DateTime Function() _nowProvider;
  final _uuid = const Uuid();

  String? _uid;
  String? _activeDateKey;
  List<DailyQuest> _quests = [];
  bool _isLoading = false;

  List<DailyQuest> get quests => _quests;
  String? get activeDateKey => _activeDateKey;
  bool get isLoading => _isLoading;

  int get completedCount => _quests.where((q) => q.isCompleted).length;
  int get claimedCount => _quests.where((q) => q.isClaimed).length;
  int get claimableCount => _quests.where((q) => q.canClaim).length;
  int get totalCount => _quests.length;

  DailyQuest? get mandatoryLoginQuest {
    for (final q in _quests) {
      if (q.questId == DailyQuestCatalog.mandatoryLoginQuestId) return q;
    }
    return null;
  }

  bool get hasUnclaimedMandatoryLogin => mandatoryLoginQuest?.canClaim ?? false;

  Duration timeUntilReset() {
    final now = _nowProvider();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    return nextMidnight.difference(now);
  }

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _activeDateKey = null;
    _quests = [];
    _isLoading = true;
    notifyListeners();

    try {
      await _syncQuestsForToday(notify: false);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ensures quests correspond to the current local calendar day.
  /// Automatically resets quests when a new day starts and marks the
  /// mandatory daily login quest as ready to claim.
  Future<void> ensureTodayQuests() async {
    await _syncQuestsForToday(notify: true);
  }

  Future<void> _syncQuestsForToday({required bool notify}) async {
    final uid = _uid;
    if (uid == null) return;

    final now = _nowProvider();
    final todayKey = DateTimeUtils.dateKey(now);
    if (_activeDateKey == todayKey && _quests.isNotEmpty) {
      return;
    }

    final existingRows = await _dataRepo.getDailyQuests(uid, todayKey);
    final byQuestId = <String, DailyQuest>{
      for (final q in existingRows) q.questId: q,
    };

    final List<DailyQuest> synced = [];
    for (final def in DailyQuestCatalog.definitions) {
      final existing = byQuestId[def.questId];
      if (existing != null) {
        if (def.type == DailyQuestType.login && existing.currentCount < 1) {
          final updated = existing.copyWith(
            currentCount: 1,
            updatedAt: now,
          );
          await _dataRepo.saveDailyQuest(updated);
          synced.add(updated);
        } else {
          synced.add(existing);
        }
      } else {
        final fresh = DailyQuest(
          id: '${uid}_${todayKey}_${def.questId}',
          uid: uid,
          questId: def.questId,
          dateKey: todayKey,
          title: def.title,
          description: def.description,
          type: def.type,
          targetCount: def.targetCount,
          currentCount: def.type == DailyQuestType.login ? 1 : 0,
          rewardItemId: DailyQuestCatalog.pickRewardItemId(def, now),
          rewardQuantity: def.rewardQuantity,
          xpReward: def.xpReward,
          isMandatory: def.isMandatory,
          isClaimed: false,
          claimedAt: null,
          updatedAt: now,
        );
        await _dataRepo.saveDailyQuest(fresh);
        synced.add(fresh);
      }
    }

    _activeDateKey = todayKey;
    _quests = synced;
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> recordProgress(DailyQuestType type, {int amount = 1}) async {
    if (_uid == null || amount <= 0) return;
    await _syncQuestsForToday(notify: false);

    final now = _nowProvider();
    bool changed = false;
    final updatedList = <DailyQuest>[];

    for (final quest in _quests) {
      if (quest.type == type && quest.currentCount < quest.targetCount) {
        final nextCount =
            (quest.currentCount + amount).clamp(0, quest.targetCount);
        final updated = quest.copyWith(
          currentCount: nextCount,
          updatedAt: now,
        );
        await _dataRepo.saveDailyQuest(updated);
        updatedList.add(updated);
        changed = true;
      } else {
        updatedList.add(quest);
      }
    }

    _quests = updatedList;
    if (changed) {
      notifyListeners();
    }
  }

  Future<RewardDrop?> claimReward(String questId) async {
    final uid = _uid;
    if (uid == null) return null;
    await _syncQuestsForToday(notify: false);

    final idx = _quests.indexWhere(
      (q) => q.questId == questId || q.id == questId,
    );
    if (idx < 0 || !_quests[idx].canClaim) {
      return null;
    }

    final quest = _quests[idx];
    final now = _nowProvider();
    final claimed = quest.copyWith(
      isClaimed: true,
      claimedAt: now,
      updatedAt: now,
    );
    _quests[idx] = claimed;
    await _dataRepo.saveDailyQuest(claimed);

    final catalogItem = PlantCatalog.findItem(quest.rewardItemId);
    final reward = RewardDrop(
      id: _uuid.v4(),
      uid: uid,
      itemId: quest.rewardItemId,
      rarity: catalogItem?.rarity ?? ItemRarity.common,
      xpGained: quest.xpReward,
      sourceTaskId: 'daily_quest_${quest.dateKey}_${quest.questId}',
      receivedAt: now,
    );

    await _inventoryVm.recordRewardDrop(
      reward,
      quantity: quest.rewardQuantity,
    );
    await _profileVm.recordProductiveActivity(
      xpDelta: quest.xpReward,
      countsForStreak: quest.type != DailyQuestType.login,
    );

    notifyListeners();
    return reward;
  }

  Future<List<RewardDrop>> claimAllAvailable() async {
    final claimableIds = _quests
        .where((q) => q.canClaim)
        .map((q) => q.questId)
        .toList();
    final drops = <RewardDrop>[];
    for (final questId in claimableIds) {
      final drop = await claimReward(questId);
      if (drop != null) drops.add(drop);
    }
    return drops;
  }

  void clearSession() {
    _uid = null;
    _activeDateKey = null;
    _quests = [];
    _isLoading = false;
    notifyListeners();
  }
}
