class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.username,
    required this.email,
    this.photoUrl,
    required this.category,
    this.xp = 0,
    this.level = 1,
    this.dailyStreak = 0,
    this.weeklyStreak = 0,
    this.lastProductiveDateKey,
    this.unlockedPlots = 6,
    this.harvestedCount = 0,
    required this.createdAt,
  });

  final String uid;
  final String fullName;
  final String username;
  final String email;
  final String? photoUrl;
  final String category;
  final int xp;
  final int level;
  final int dailyStreak;
  final int weeklyStreak;
  final String? lastProductiveDateKey;
  final int unlockedPlots;
  final int harvestedCount;
  final DateTime createdAt;

  /// XP required to advance from current level to next level.
  int get xpForNextLevel => level * 150;

  int get xpIntoCurrentLevel {
    int remaining = xp;
    int lvl = 1;
    while (remaining >= lvl * 150) {
      remaining -= lvl * 150;
      lvl++;
    }
    return remaining;
  }

  double get levelProgressRatio {
    final needed = xpForNextLevel;
    if (needed <= 0) return 0;
    return (xpIntoCurrentLevel / needed).clamp(0.0, 1.0);
  }

  static int calculateLevelFromXp(int totalXp) {
    int remaining = totalXp;
    int lvl = 1;
    while (remaining >= lvl * 150) {
      remaining -= lvl * 150;
      lvl++;
    }
    return lvl;
  }

  UserProfile copyWith({
    String? fullName,
    String? username,
    String? email,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? category,
    int? xp,
    int? level,
    int? dailyStreak,
    int? weeklyStreak,
    String? lastProductiveDateKey,
    int? unlockedPlots,
    int? harvestedCount,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      category: category ?? this.category,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      weeklyStreak: weeklyStreak ?? this.weeklyStreak,
      lastProductiveDateKey: lastProductiveDateKey ?? this.lastProductiveDateKey,
      unlockedPlots: unlockedPlots ?? this.unlockedPlots,
      harvestedCount: harvestedCount ?? this.harvestedCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'username': username,
        'email': email,
        'photoUrl': photoUrl,
        'category': category,
        'xp': xp,
        'level': level,
        'dailyStreak': dailyStreak,
        'weeklyStreak': weeklyStreak,
        'lastProductiveDateKey': lastProductiveDateKey,
        'unlockedPlots': unlockedPlots,
        'harvestedCount': harvestedCount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final xpVal = (map['xp'] as num?)?.toInt() ?? 0;
    return UserProfile(
      uid: map['uid'] as String,
      fullName: (map['fullName'] as String?) ?? 'Pengguna StudyPlan',
      username: (map['username'] as String?) ?? 'studyplan_user',
      email: (map['email'] as String?) ?? '',
      photoUrl: map['photoUrl'] as String?,
      category: (map['category'] as String?) ?? 'Mahasiswa',
      xp: xpVal,
      level: (map['level'] as num?)?.toInt() ?? calculateLevelFromXp(xpVal),
      dailyStreak: (map['dailyStreak'] as num?)?.toInt() ?? 0,
      weeklyStreak: (map['weeklyStreak'] as num?)?.toInt() ?? 0,
      lastProductiveDateKey: map['lastProductiveDateKey'] as String?,
      unlockedPlots: (map['unlockedPlots'] as num?)?.toInt() ?? 6,
      harvestedCount: (map['harvestedCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
