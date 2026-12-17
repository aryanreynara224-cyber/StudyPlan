class StudyGoal {
  const StudyGoal({
    required this.id,
    required this.uid,
    required this.title,
    required this.subject,
    required this.targetMinutes,
    required this.loggedMinutes,
    required this.isWeekly,
    required this.periodKey,
    this.completed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String subject;
  final int targetMinutes;
  final int loggedMinutes;
  final bool isWeekly;
  final String periodKey;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get progressRatio {
    if (targetMinutes <= 0) return 0;
    return (loggedMinutes / targetMinutes).clamp(0.0, 1.0);
  }

  StudyGoal copyWith({
    String? title,
    String? subject,
    int? targetMinutes,
    int? loggedMinutes,
    bool? isWeekly,
    String? periodKey,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return StudyGoal(
      id: id,
      uid: uid,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      loggedMinutes: loggedMinutes ?? this.loggedMinutes,
      isWeekly: isWeekly ?? this.isWeekly,
      periodKey: periodKey ?? this.periodKey,
      completed: completed ?? this.completed,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'title': title,
        'subject': subject,
        'targetMinutes': targetMinutes,
        'loggedMinutes': loggedMinutes,
        'isWeekly': isWeekly ? 1 : 0,
        'periodKey': periodKey,
        'completed': completed ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory StudyGoal.fromMap(Map<String, dynamic> map) {
    final weeklyRaw = map['isWeekly'];
    final completedRaw = map['completed'];
    return StudyGoal(
      id: map['id'] as String,
      uid: map['uid'] as String,
      title: (map['title'] as String?) ?? '',
      subject: (map['subject'] as String?) ?? 'Umum',
      targetMinutes: (map['targetMinutes'] as num?)?.toInt() ?? 60,
      loggedMinutes: (map['loggedMinutes'] as num?)?.toInt() ?? 0,
      isWeekly: weeklyRaw == true || weeklyRaw == 1,
      periodKey: (map['periodKey'] as String?) ?? '',
      completed: completedRaw == true || completedRaw == 1,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
