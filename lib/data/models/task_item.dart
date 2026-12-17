import 'dart:convert';

enum TaskPriority { low, medium, high, urgent }

class TaskChecklistStep {
  const TaskChecklistStep({
    required this.id,
    required this.title,
    this.done = false,
  });

  final String id;
  final String title;
  final bool done;

  TaskChecklistStep copyWith({String? title, bool? done}) => TaskChecklistStep(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'done': done,
      };

  factory TaskChecklistStep.fromMap(Map<String, dynamic> map) =>
      TaskChecklistStep(
        id: (map['id'] as String?) ?? '',
        title: (map['title'] as String?) ?? '',
        done: (map['done'] as bool?) ?? false,
      );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.deadline,
    required this.priority,
    required this.category,
    this.isCompleted = false,
    this.completedAt,
    this.rewardClaimed = false,
    this.checklist = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String description;
  final DateTime deadline;
  final TaskPriority priority;
  final String category;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool rewardClaimed;
  final List<TaskChecklistStep> checklist;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskItem copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    TaskPriority? priority,
    String? category,
    bool? isCompleted,
    DateTime? completedAt,
    bool? rewardClaimed,
    List<TaskChecklistStep>? checklist,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: id,
      uid: uid,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      checklist: checklist ?? this.checklist,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'title': title,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'priority': priority.name,
        'category': category,
        'isCompleted': isCompleted ? 1 : 0,
        'completedAt': completedAt?.toIso8601String(),
        'rewardClaimed': rewardClaimed ? 1 : 0,
        'checklistJson': jsonEncode(checklist.map((e) => e.toMap()).toList()),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    final rawChecklist = map['checklistJson'];
    List<TaskChecklistStep> parsedChecklist = [];
    if (rawChecklist is String && rawChecklist.isNotEmpty) {
      final list = jsonDecode(rawChecklist) as List<dynamic>;
      parsedChecklist = list
          .map((e) => TaskChecklistStep.fromMap(e as Map<String, dynamic>))
          .toList();
    } else if (map['checklist'] is List) {
      parsedChecklist = (map['checklist'] as List)
          .map((e) => TaskChecklistStep.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final completedRaw = map['isCompleted'];
    final claimedRaw = map['rewardClaimed'];

    return TaskItem(
      id: map['id'] as String,
      uid: map['uid'] as String,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      deadline: DateTime.tryParse((map['deadline'] as String?) ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      category: (map['category'] as String?) ?? 'Tugas',
      isCompleted: completedRaw == true || completedRaw == 1,
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'].toString())
          : null,
      rewardClaimed: claimedRaw == true || claimedRaw == 1,
      checklist: parsedChecklist,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
