import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/schedule_item.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

class ScheduleViewModel extends ChangeNotifier {
  ScheduleViewModel({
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
  List<ScheduleItem> _schedules = [];
  DateTime _selectedDate = DateTime.now();
  bool _isWeeklyView = false;
  bool _isLoading = false;

  List<ScheduleItem> get schedules => _schedules;
  DateTime get selectedDate => _selectedDate;
  bool get isWeeklyView => _isWeeklyView;
  bool get isLoading => _isLoading;

  List<ScheduleItem> schedulesForWeekday(int weekday) {
    final list = _schedules.where((s) => s.weekday == weekday).toList();
    list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  List<ScheduleItem> get schedulesForSelectedDate =>
      schedulesForWeekday(_selectedDate.weekday);

  List<ScheduleItem> get schedulesForToday =>
      schedulesForWeekday(DateTime.now().weekday);

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    try {
      _schedules = await _dataRepo.getSchedules(uid);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSession() {
    _uid = null;
    _schedules = [];
    _selectedDate = DateTime.now();
    _isWeeklyView = false;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void shiftDay(int deltaDays) {
    _selectedDate = _selectedDate.add(Duration(days: deltaDays));
    notifyListeners();
  }

  void toggleWeeklyView() {
    _isWeeklyView = !_isWeeklyView;
    notifyListeners();
  }

  Future<void> saveSchedule({
    String? id,
    String? fallbackUid,
    required String subjectName,
    required String instructorName,
    required String room,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    required String category,
    required int colorHex,
  }) async {
    final uid = (_uid != null && _uid!.isNotEmpty) ? _uid : fallbackUid;
    if (uid == null || uid.isEmpty) {
      throw Exception('Sesi pengguna belum aktif. Silakan login ulang.');
    }
    _uid = uid;

    final now = DateTime.now();
    final existing = id != null
        ? _schedules.where((e) => e.id == id).firstOrNull
        : null;

    final item = ScheduleItem(
      id: existing?.id ?? _uuid.v4(),
      uid: uid,
      subjectName: subjectName.trim(),
      instructorName: instructorName.trim(),
      room: room.trim(),
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      category: category,
      colorHex: colorHex,
      statusByDate: existing?.statusByDate ?? const {},
      updatedAt: now,
    );

    await _dataRepo.saveSchedule(item);
    if (existing != null) {
      final idx = _schedules.indexWhere((e) => e.id == item.id);
      if (idx >= 0) _schedules[idx] = item;
    } else {
      _schedules = [..._schedules, item];
    }
    notifyListeners();

    final settings = _profileVm.settings ?? UserSettings(uid: uid, updatedAt: now);
    unawaited(NotificationService.instance.scheduleClassReminder(item, settings));
  }

  Future<void> cycleStatusForSelectedDate(ScheduleItem item) async {
    final key = DateTimeUtils.dateKey(_selectedDate);
    final current = item.statusForDate(key);
    final next = switch (current) {
      ScheduleDayStatus.pending => ScheduleDayStatus.attended,
      ScheduleDayStatus.attended => ScheduleDayStatus.missed,
      ScheduleDayStatus.missed => ScheduleDayStatus.pending,
    };

    final updatedMap = Map<String, ScheduleDayStatus>.from(item.statusByDate);
    updatedMap[key] = next;

    final updated = item.copyWith(
      statusByDate: updatedMap,
      updatedAt: DateTime.now(),
    );
    await _dataRepo.saveSchedule(updated);

    final idx = _schedules.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _schedules[idx] = updated;
    }

    if (next == ScheduleDayStatus.attended) {
      await _profileVm.recordProductiveActivity(
        xpDelta: 15,
        countsForStreak: true,
      );
      await _dailyQuestVm?.recordProgress(DailyQuestType.academicActivity);
    }

    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _dataRepo.deleteSchedule(uid, id);
    _schedules.removeWhere((e) => e.id == id);
    unawaited(NotificationService.instance.cancelScheduleReminder(id));
    notifyListeners();
  }
}
