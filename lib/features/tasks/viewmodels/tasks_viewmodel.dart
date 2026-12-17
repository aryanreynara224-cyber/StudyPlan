import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/reward_engine.dart';
import '../../../data/models/reward_drop.dart';
import '../../../data/models/task_item.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

enum TaskFilterMode { all, pending, completed }

class TasksViewModel extends ChangeNotifier {
  TasksViewModel({
    required UserDataRepository dataRepo,
    required InventoryViewModel inventoryVm,
    required ProfileViewModel profileVm,
    DailyQuestViewModel? dailyQuestVm,
  })  : _dataRepo = dataRepo,
        _inventoryVm = inventoryVm,
        _profileVm = profileVm,
        _dailyQuestVm = dailyQuestVm;

  final UserDataRepository _dataRepo;
  final InventoryViewModel _inventoryVm;
  final ProfileViewModel _profileVm;
  final DailyQuestViewModel? _dailyQuestVm;
  final _uuid = const Uuid();

  String? _uid;
  List<TaskItem> _tasks = [];
  TaskFilterMode _filterMode = TaskFilterMode.pending;
  String? _categoryFilter;
  String _searchQuery = '';
  bool _isLoading = false;

  List<TaskItem> get allTasks => _tasks;
  TaskFilterMode get filterMode => _filterMode;
  String? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<TaskItem> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted).toList();
  List<TaskItem> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  List<TaskItem> get filteredTasks {
    return _tasks.where((task) {
      if (_filterMode == TaskFilterMode.pending && task.isCompleted) {
        return false;
      }
      if (_filterMode == TaskFilterMode.completed && !task.isCompleted) {
        return false;
      }
      if (_categoryFilter != null &&
          _categoryFilter!.isNotEmpty &&
          task.category != _categoryFilter) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        if (!task.title.toLowerCase().contains(q) &&
            !task.description.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _dataRepo.getTasks(uid);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSession() {
    _uid = null;
    _tasks = [];
    _filterMode = TaskFilterMode.pending;
    _categoryFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  void setFilterMode(TaskFilterMode mode) {
    _filterMode = mode;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> saveTask({
    String? id,
    String? fallbackUid,
    required String title,
    required String description,
    required DateTime deadline,
    required TaskPriority priority,
    required String category,
    required List<TaskChecklistStep> checklist,
  }) async {
    final uid = (_uid != null && _uid!.isNotEmpty) ? _uid : fallbackUid;
    if (uid == null || uid.isEmpty) {
      throw Exception('Sesi pengguna belum aktif. Silakan login ulang.');
    }
    _uid = uid;

    final now = DateTime.now();
    final existing = id != null ? _tasks.where((t) => t.id == id).firstOrNull : null;

    final task = TaskItem(
      id: existing?.id ?? _uuid.v4(),
      uid: uid,
      title: title.trim(),
      description: description.trim(),
      deadline: deadline,
      priority: priority,
      category: category,
      isCompleted: existing?.isCompleted ?? false,
      completedAt: existing?.completedAt,
      rewardClaimed: existing?.rewardClaimed ?? false,
      checklist: checklist,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _dataRepo.saveTask(task);
    if (existing != null) {
      final idx = _tasks.indexWhere((t) => t.id == task.id);
      if (idx >= 0) _tasks[idx] = task;
    } else {
      _tasks = [task, ..._tasks];
    }
    _tasks.sort((a, b) => a.deadline.compareTo(b.deadline));
    notifyListeners();

    final settings = _profileVm.settings ?? UserSettings(uid: uid, updatedAt: now);
    unawaited(NotificationService.instance.scheduleTaskReminder(task, settings));
  }

  Future<void> toggleChecklistStep(TaskItem task, String stepId) async {
    final updatedChecklist = task.checklist.map((step) {
      if (step.id == stepId) {
        return step.copyWith(done: !step.done);
      }
      return step;
    }).toList();

    final updated = task.copyWith(
      checklist: updatedChecklist,
      updatedAt: DateTime.now(),
    );
    await _dataRepo.saveTask(updated);
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) _tasks[idx] = updated;
    notifyListeners();
  }

  /// Toggles task completion.
  /// Returns a [RewardDrop] ONLY the first time this task is completed
  /// (`rewardClaimed == false`), preventing infinite reward farming.
  Future<RewardDrop?> toggleTaskCompletion(TaskItem task) async {
    final uid = _uid;
    if (uid == null) return null;

    final now = DateTime.now();
    final completing = !task.isCompleted;
    RewardDrop? rewardDrop;

    final shouldGrantReward = completing && !task.rewardClaimed;
    if (shouldGrantReward) {
      rewardDrop = RewardEngine.rollTaskReward(
        uid: uid,
        task: task,
        rewardId: _uuid.v4(),
      );
    }

    final updated = task.copyWith(
      isCompleted: completing,
      completedAt: completing ? now : null,
      rewardClaimed: task.rewardClaimed || completing,
      updatedAt: now,
    );

    await _dataRepo.saveTask(updated);
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) _tasks[idx] = updated;

    if (completing) {
      unawaited(NotificationService.instance.cancelTaskReminder(task.id));
    } else {
      final settings =
          _profileVm.settings ?? UserSettings(uid: uid, updatedAt: now);
      unawaited(
        NotificationService.instance.scheduleTaskReminder(updated, settings),
      );
    }

    if (rewardDrop != null) {
      await _inventoryVm.recordRewardDrop(rewardDrop);
      await _profileVm.recordProductiveActivity(
        xpDelta: rewardDrop.xpGained,
        countsForStreak: true,
      );

      final completedCount = _tasks.where((t) => t.isCompleted).length;
      if (completedCount >= 1) {
        await _profileVm.unlockAchievement('first_task');
      }
      if (completedCount >= 10) {
        await _profileVm.unlockAchievement('task_master_10');
      }
      await _dailyQuestVm?.recordProgress(DailyQuestType.completeTask);
    }

    notifyListeners();
    return rewardDrop;
  }

  Future<void> deleteTask(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _dataRepo.deleteTask(uid, id);
    _tasks.removeWhere((t) => t.id == id);
    unawaited(NotificationService.instance.cancelTaskReminder(id));
    notifyListeners();
  }
}
