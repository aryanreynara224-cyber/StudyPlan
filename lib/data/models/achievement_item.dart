class UserAchievement {
  const UserAchievement({
    required this.id,
    required this.uid,
    required this.achievementId,
    required this.unlockedAt,
  });

  final String id;
  final String uid;
  final String achievementId;
  final DateTime unlockedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'achievementId': achievementId,
        'unlockedAt': unlockedAt.toIso8601String(),
      };

  factory UserAchievement.fromMap(Map<String, dynamic> map) => UserAchievement(
        id: map['id'] as String,
        uid: map['uid'] as String,
        achievementId: (map['achievementId'] as String?) ?? '',
        unlockedAt: DateTime.tryParse((map['unlockedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
