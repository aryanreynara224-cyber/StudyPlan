import '../../core/constants/daily_quest_catalog.dart';

class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.uid,
    required this.questId,
    required this.dateKey,
    required this.title,
    required this.description,
    required this.type,
    required this.targetCount,
    required this.currentCount,
    required this.rewardItemId,
    required this.rewardQuantity,
    required this.xpReward,
    required this.isMandatory,
    required this.isClaimed,
    this.claimedAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String questId;
  final String dateKey;
  final String title;
  final String description;
  final DailyQuestType type;
  final int targetCount;
  final int currentCount;
  final String rewardItemId;
  final int rewardQuantity;
  final int xpReward;
  final bool isMandatory;
  final bool isClaimed;
  final DateTime? claimedAt;
  final DateTime updatedAt;

  bool get isCompleted => currentCount >= targetCount;
  bool get canClaim => isCompleted && !isClaimed;

  double get progressRatio {
    if (targetCount <= 0) return 1.0;
    return (currentCount / targetCount).clamp(0.0, 1.0);
  }

  DailyQuest copyWith({
    int? currentCount,
    String? rewardItemId,
    int? rewardQuantity,
    bool? isClaimed,
    DateTime? claimedAt,
    DateTime? updatedAt,
  }) {
    return DailyQuest(
      id: id,
      uid: uid,
      questId: questId,
      dateKey: dateKey,
      title: title,
      description: description,
      type: type,
      targetCount: targetCount,
      currentCount: currentCount ?? this.currentCount,
      rewardItemId: rewardItemId ?? this.rewardItemId,
      rewardQuantity: rewardQuantity ?? this.rewardQuantity,
      xpReward: xpReward,
      isMandatory: isMandatory,
      isClaimed: isClaimed ?? this.isClaimed,
      claimedAt: claimedAt ?? this.claimedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'questId': questId,
        'dateKey': dateKey,
        'title': title,
        'description': description,
        'questType': type.name,
        'targetCount': targetCount,
        'currentCount': currentCount,
        'rewardItemId': rewardItemId,
        'rewardQuantity': rewardQuantity,
        'xpReward': xpReward,
        'isMandatory': isMandatory ? 1 : 0,
        'isClaimed': isClaimed ? 1 : 0,
        'claimedAt': claimedAt?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyQuest.fromMap(Map<String, dynamic> map) {
    final rawClaimed = map['isClaimed'];
    final rawMandatory = map['isMandatory'];
    return DailyQuest(
      id: map['id'] as String,
      uid: map['uid'] as String,
      questId: (map['questId'] as String?) ?? '',
      dateKey: (map['dateKey'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      type: DailyQuestType.values.firstWhere(
        (e) => e.name == map['questType'],
        orElse: () => DailyQuestType.login,
      ),
      targetCount: (map['targetCount'] as num?)?.toInt() ?? 1,
      currentCount: (map['currentCount'] as num?)?.toInt() ?? 0,
      rewardItemId: (map['rewardItemId'] as String?) ?? 'seed_daisy_sunny',
      rewardQuantity: (map['rewardQuantity'] as num?)?.toInt() ?? 1,
      xpReward: (map['xpReward'] as num?)?.toInt() ?? 25,
      isMandatory: rawMandatory == 1 || rawMandatory == true,
      isClaimed: rawClaimed == 1 || rawClaimed == true,
      claimedAt: map['claimedAt'] != null
          ? DateTime.tryParse(map['claimedAt'] as String)
          : null,
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
