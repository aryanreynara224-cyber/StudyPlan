class StudySession {
  const StudySession({
    required this.id,
    required this.uid,
    this.goalId,
    required this.subject,
    required this.durationMinutes,
    required this.xpEarned,
    required this.completedAt,
  });

  final String id;
  final String uid;
  final String? goalId;
  final String subject;
  final int durationMinutes;
  final int xpEarned;
  final DateTime completedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'goalId': goalId,
        'subject': subject,
        'durationMinutes': durationMinutes,
        'xpEarned': xpEarned,
        'completedAt': completedAt.toIso8601String(),
      };

  factory StudySession.fromMap(Map<String, dynamic> map) => StudySession(
        id: map['id'] as String,
        uid: map['uid'] as String,
        goalId: map['goalId'] as String?,
        subject: (map['subject'] as String?) ?? 'Fokus Belajar',
        durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 25,
        xpEarned: (map['xpEarned'] as num?)?.toInt() ?? 20,
        completedAt: DateTime.tryParse((map['completedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
