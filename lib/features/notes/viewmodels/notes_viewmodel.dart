import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../../../data/models/study_note.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';

class NotesViewModel extends ChangeNotifier {
  NotesViewModel({
    required UserDataRepository dataRepo,
    DailyQuestViewModel? dailyQuestVm,
  })  : _dataRepo = dataRepo,
        _dailyQuestVm = dailyQuestVm;

  final UserDataRepository _dataRepo;
  final DailyQuestViewModel? _dailyQuestVm;
  final _uuid = const Uuid();

  String? _uid;
  List<StudyNote> _notes = [];
  String _searchQuery = '';
  String? _categoryFilter;
  bool _isLoading = false;

  List<StudyNote> get notes => _notes;
  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  bool get isLoading => _isLoading;

  List<StudyNote> get filteredNotes {
    return _notes.where((n) {
      if (_categoryFilter != null &&
          _categoryFilter!.isNotEmpty &&
          n.category != _categoryFilter) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        if (!n.title.toLowerCase().contains(q) &&
            !n.content.toLowerCase().contains(q)) {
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

    _notes = await _dataRepo.getNotes(uid);
    _isLoading = false;
    notifyListeners();
  }

  void clearSession() {
    _uid = null;
    _notes = [];
    _searchQuery = '';
    _categoryFilter = null;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> saveNote({
    String? id,
    required String title,
    required String content,
    required String category,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    final now = DateTime.now();
    final existing =
        id != null ? _notes.where((n) => n.id == id).firstOrNull : null;

    final note = StudyNote(
      id: existing?.id ?? _uuid.v4(),
      uid: uid,
      title: title.trim(),
      content: content.trim(),
      category: category,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      isSynced: FirebaseBootstrap.isFirebaseReady,
    );

    await _dataRepo.saveNote(note);
    if (existing != null) {
      final idx = _notes.indexWhere((n) => n.id == note.id);
      if (idx >= 0) _notes[idx] = note;
    } else {
      _notes = [note, ..._notes];
    }
    await _dailyQuestVm?.recordProgress(DailyQuestType.academicActivity);
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _dataRepo.deleteNote(uid, id);
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}
