enum DailyQuestType {
  login,
  completeTask,
  studyMinutes,
  gardenCare,
  academicActivity,
}

class DailyQuestDefinition {
  const DailyQuestDefinition({
    required this.questId,
    required this.title,
    required this.description,
    required this.type,
    required this.targetCount,
    required this.xpReward,
    required this.rewardQuantity,
    required this.rewardPool,
    this.isMandatory = false,
  });

  final String questId;
  final String title;
  final String description;
  final DailyQuestType type;
  final int targetCount;
  final int xpReward;
  final int rewardQuantity;
  final List<String> rewardPool;
  final bool isMandatory;
}

class DailyQuestCatalog {
  DailyQuestCatalog._();

  static const String mandatoryLoginQuestId = 'daily_login';

  static const List<DailyQuestDefinition> definitions = [
    DailyQuestDefinition(
      questId: mandatoryLoginQuestId,
      title: 'Absen Login Harian',
      description:
          'Masuk ke akun StudyPlan hari ini untuk mengambil bekal benih wajib ke inventory.',
      type: DailyQuestType.login,
      targetCount: 1,
      xpReward: 25,
      rewardQuantity: 1,
      isMandatory: true,
      rewardPool: [
        'seed_daisy_sunny',
        'seed_mint_fresh',
        'seed_cherry_tomato',
        'seed_tulip_coral',
        'seed_carrot_gold',
        'seed_lavender_calm',
        'seed_strawberry_sweet',
      ],
    ),
    DailyQuestDefinition(
      questId: 'daily_complete_task',
      title: 'Selesaikan 1 Tugas',
      description: 'Tandai minimal 1 tugas belajar sebagai selesai hari ini.',
      type: DailyQuestType.completeTask,
      targetCount: 1,
      xpReward: 40,
      rewardQuantity: 1,
      rewardPool: [
        'pot_terracotta',
        'pot_ceramic_white',
        'pot_pastel_pink',
        'seed_tulip_coral',
        'decor_stone_lantern',
        'pot_sky_glazed',
      ],
    ),
    DailyQuestDefinition(
      questId: 'daily_study_focus',
      title: 'Fokus Belajar 25 Menit',
      description:
          'Catat minimal 25 menit sesi fokus belajar di menu Target & Fokus.',
      type: DailyQuestType.studyMinutes,
      targetCount: 25,
      xpReward: 55,
      rewardQuantity: 1,
      rewardPool: [
        'fert_organic',
        'fert_bloom_boost',
        'seed_lavender_calm',
        'seed_sakura_mini',
        'tool_rain_sprinkler',
      ],
    ),
    DailyQuestDefinition(
      questId: 'daily_garden_care',
      title: 'Rawat Kebun Virtual',
      description:
          'Tanam benih, siram, beri pupuk, atau panen tanaman di kebunmu hari ini.',
      type: DailyQuestType.gardenCare,
      targetCount: 1,
      xpReward: 35,
      rewardQuantity: 1,
      rewardPool: [
        'tool_watering_basic',
        'fert_organic',
        'seed_strawberry_sweet',
        'pot_ceramic_white',
      ],
    ),
    DailyQuestDefinition(
      questId: 'daily_academic_activity',
      title: 'Catat Materi atau Hadiri Jadwal',
      description:
          'Simpan 1 catatan materi atau tandai 1 jadwal hadir hari ini.',
      type: DailyQuestType.academicActivity,
      targetCount: 1,
      xpReward: 35,
      rewardQuantity: 1,
      rewardPool: [
        'decor_stone_lantern',
        'decor_wooden_bench',
        'decor_bird_bath',
        'pot_pastel_pink',
        'seed_carrot_gold',
      ],
    ),
  ];

  static DailyQuestDefinition? findDefinition(String questId) {
    for (final def in definitions) {
      if (def.questId == questId) return def;
    }
    return null;
  }

  /// Deterministically picks a reward item ID for [def] on [date],
  /// so consecutive days cycle through fresh inventory rewards.
  static String pickRewardItemId(DailyQuestDefinition def, DateTime date) {
    if (def.rewardPool.isEmpty) return 'seed_daisy_sunny';
    final questOffset = def.questId.codeUnits.fold<int>(0, (a, b) => a + b);
    final daySeed = date.year * 372 + date.month * 31 + date.day + questOffset;
    return def.rewardPool[daySeed % def.rewardPool.length];
  }
}
