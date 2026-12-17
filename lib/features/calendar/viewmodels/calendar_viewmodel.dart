import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/academic_event.dart';
import '../../../data/repositories/user_data_repository.dart';

class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({required UserDataRepository dataRepo})
      : _dataRepo = dataRepo;

  final UserDataRepository _dataRepo;
  final _uuid = const Uuid();

  String? _uid;
  List<AcademicEvent> _events = [];
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool _isLoading = false;

  List<AcademicEvent> get events => _events;
  DateTime get selectedDay => _selectedDay;
  DateTime get focusedDay => _focusedDay;
  bool get isLoading => _isLoading;

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    _events = await _dataRepo.getAcademicEvents(uid);
    _isLoading = false;
    notifyListeners();
  }

  void clearSession() {
    _uid = null;
    _events = [];
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    notifyListeners();
  }

  void selectDay(DateTime selected, DateTime focused) {
    _selectedDay = selected;
    _focusedDay = focused;
    notifyListeners();
  }

  List<AcademicEvent> eventsForDay(DateTime day) {
    final key = DateTimeUtils.dateKey(day);
    return _events
        .where((e) => DateTimeUtils.dateKey(e.dateTime) == key)
        .toList();
  }

  Future<void> saveEvent({
    String? id,
    required String title,
    required String description,
    required DateTime dateTime,
    required AcademicEventType eventType,
    required int colorHex,
    bool isImportant = false,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    final now = DateTime.now();
    final existing =
        id != null ? _events.where((e) => e.id == id).firstOrNull : null;

    final event = AcademicEvent(
      id: existing?.id ?? _uuid.v4(),
      uid: uid,
      title: title.trim(),
      description: description.trim(),
      dateTime: dateTime,
      eventType: eventType,
      colorHex: colorHex,
      isImportant: isImportant,
      updatedAt: now,
    );

    await _dataRepo.saveAcademicEvent(event);
    if (existing != null) {
      final idx = _events.indexWhere((e) => e.id == event.id);
      if (idx >= 0) _events[idx] = event;
    } else {
      _events = [..._events, event];
    }
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _dataRepo.deleteAcademicEvent(uid, id);
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
