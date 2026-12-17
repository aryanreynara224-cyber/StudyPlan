import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/study_goal.dart';
import '../../../data/models/study_session.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

class StudyGoalsViewModel extends ChangeNotifier {
  StudyGoalsViewModel({
    required UserDataRepository dataRepo,
    required ProfileViewModel profileVm,
    DailyQuestViewModel? dailyQuestVm,
  })  : _dataRepo = dataRepo,
        _profileVm = profileVm,
        _dailyQuestVm = dailyQuestVm;

  final UserDataRepository _dataRepo;
  final ProfileViewModel _profileVm;
  final DailyQuestViewModel? _dailyQuestVm;
  final _uuid = const Uuid();

  String? _uid;
  List<StudyGoal> _goals = [];
  List<StudySession> _sessions = [];
  bool _isLoading = false;

  // Focus timer state (in-session stopwatch/countdown)
  Timer? _ticker;
  int _timerTargetMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _isTimerRunning = false;
  String? _activeGoalId;
  String _timerSubject = 'Sesi Fokus';

  List<StudyGoal> get goals => _goals;
  List<StudySession> get sessions => _sessions;
  bool get isLoading => _isLoading;
  int get timerTargetMinutes => _timerTargetMinutes;
  int get remainingSeconds => _remainingSeconds;
  bool get isTimerRunning => _isTimerRunning;
  String? get activeGoalId => _activeGoalId;
  String get timerSubject => _timerSubject;

  int get totalMinutesLogged =>
      _sessions.fold(0, (sum, s) => sum + s.durationMinutes);

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _dataRepo.getStudyGoals(uid),
      _dataRepo.getStudySessions(uid),
    ]);
    _goals = results[0] as List<StudyGoal>;
    _sessions = results[1] as List<StudySession>;
    _isLoading = false;
    notifyListeners();
  }

  void clearSession() {
    _ticker?.cancel();
    _ticker = null;
    _uid = null;
    _goals = [];
    _sessions = [];
    _isTimerRunning = false;
    _timerTargetMinutes = 25;
    _remainingSeconds = 25 * 60;
    _activeGoalId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void configureTimer({
    required int minutes,
    String? goalId,
    String? subject,
  }) {
    if (_isTimerRunning) return;
    _timerTargetMinutes = minutes.clamp(5, 180);
    _remainingSeconds = _timerTargetMinutes * 60;
    _activeGoalId = goalId;
    if (subject != null && subject.isNotEmpty) {
      _timerSubject = subject;
    }
    notifyListeners();
  }

  void startTimer({VoidCallback? onCompleted}) {
    if (_isTimerRunning) return;
    _isTimerRunning = true;
    notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (_remainingSeconds <= 1) {
        t.cancel();
        _isTimerRunning = false;
        _remainingSeconds = 0;
        await logStudySession(
          goalId: _activeGoalId,
          subject: _timerSubject,
          minutes: _timerTargetMinutes,
        );
        _remainingSeconds = _timerTargetMinutes * 60;
        onCompleted?.call();
        notifyListeners();
      } else {
        _remainingSeconds -= 1;
        notifyListeners();
      }
    });
  }

  void pauseTimer() {
    _ticker?.cancel();
    _isTimerRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _ticker?.cancel();
    _isTimerRunning = false;
    _remainingSeconds = _timerTargetMinutes * 60;
    notifyListeners();
  }

  Future<void> saveGoal({
    String? id,
    required String title,
    required String subject,
    required int targetMinutes,
    required bool isWeekly,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    final now = DateTime.now();
    final existing =
        id != null ? _goals.where((g) => g.id == id).firstOrNull : null;

    final goal = StudyGoal(
      id: existing?.id ?? _uuid.v4(),
      uid: uid,
      title: title.trim(),
      subject: subject.trim(),
      targetMinutes: targetMinutes,
      loggedMinutes: existing?.loggedMinutes ?? 0,
      isWeekly: isWeekly,
      periodKey: DateTimeUtils.dateKey(now),
      completed: existing?.completed ?? false,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _dataRepo.saveStudyGoal(goal);
    if (existing != null) {
      final idx = _goals.indexWhere((g) => g.id == goal.id);
      if (idx >= 0) _goals[idx] = goal;
    } else {
      _goals = [goal, ..._goals];
    }
    notifyListeners();
  }

  Future<void> logStudySession({
    String? goalId,
    required String subject,
    required int minutes,
  }) async {
    final uid = _uid;
    if (uid == null || minutes <= 0) return;

    final xp = (minutes * 1.2).round().clamp(10, 200);
    final session = StudySession(
      id: _uuid.v4(),
      uid: uid,
      goalId: goalId,
      subject: subject,
      durationMinutes: minutes,
      xpEarned: xp,
      completedAt: DateTime.now(),
    );

    await _dataRepo.saveStudySession(session);
    _sessions = [session, ..._sessions];

    if (goalId != null) {
      final idx = _goals.indexWhere((g) => g.id == goalId);
      if (idx >= 0) {
        final goal = _goals[idx];
        final newLogged = goal.loggedMinutes + minutes;
        final updatedGoal = goal.copyWith(
          loggedMinutes: newLogged,
          completed: newLogged >= goal.targetMinutes,
          updatedAt: DateTime.now(),
        );
        await _dataRepo.saveStudyGoal(updatedGoal);
        _goals[idx] = updatedGoal;
      }
    }

    await _profileVm.recordProductiveActivity(
      xpDelta: xp,
      countsForStreak: true,
    );
    if (totalMinutesLogged >= 120) {
      await _profileVm.unlockAchievement('study_focus_120');
    }
    await _dailyQuestVm?.recordProgress(
      DailyQuestType.studyMinutes,
      amount: minutes,
    );

    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _dataRepo.deleteStudyGoal(uid, id);
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  /// Returns minutes studied for each of the last 7 days (oldest -> today).
  List<({String label, int minutes})> last7DaysProductivity() {
    final now = DateTime.now();
    const shortDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final List<({String label, int minutes})> result = [];
    for (int offset = 6; offset >= 0; offset--) {
      final day = now.subtract(Duration(days: offset));
      final key = DateTimeUtils.dateKey(day);
      final total = _sessions
          .where((s) => DateTimeUtils.dateKey(s.completedAt) == key)
          .fold<int>(0, (sum, s) => sum + s.durationMinutes);
      result.add((label: shortDays[day.weekday - 1], minutes: total));
    }
    return result;
  }
}
