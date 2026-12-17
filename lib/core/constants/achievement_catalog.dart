class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.targetValue,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String description;
  final String iconName;
  final int targetValue;
  final int xpReward;
}

class AchievementCatalog {
  AchievementCatalog._();

  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'first_task',
      title: 'Langkah Pertama',
      description: 'Selesaikan tugas pertamamu di StudyPlan.',
      iconName: 'check_circle',
      targetValue: 1,
      xpReward: 40,
    ),
    AchievementDefinition(
      id: 'task_master_10',
      title: 'Penakluk Tugas',
      description: 'Selesaikan 10 tugas produktif.',
      iconName: 'award',
      targetValue: 10,
      xpReward: 120,
    ),
    AchievementDefinition(
      id: 'streak_3',
      title: 'Konsisten 3 Hari',
      description: 'Pertahankan daily streak selama 3 hari berturut-turut.',
      iconName: 'flame',
      targetValue: 3,
      xpReward: 80,
    ),
    AchievementDefinition(
      id: 'streak_7',
      title: 'Minggu Produktif',
      description: 'Pertahankan daily streak selama 7 hari berturut-turut.',
      iconName: 'zap',
      targetValue: 7,
      xpReward: 200,
    ),
    AchievementDefinition(
      id: 'first_plant',
      title: 'Tukang Kebun Pemula',
      description: 'Tanam benih pertamamu di kebun virtual.',
      iconName: 'sprout',
      targetValue: 1,
      xpReward: 50,
    ),
    AchievementDefinition(
      id: 'first_harvest',
      title: 'Panen Perdana',
      description: 'Rawat tanaman hingga mekar dan berhasil dipanen.',
      iconName: 'flower',
      targetValue: 1,
      xpReward: 100,
    ),
    AchievementDefinition(
      id: 'collector_5',
      title: 'Kolektor Botani',
      description: 'Panen 5 tanaman di kebun virtualmu.',
      iconName: 'trees',
      targetValue: 5,
      xpReward: 250,
    ),
    AchievementDefinition(
      id: 'study_focus_120',
      title: 'Fokus Mendalam',
      description: 'Kumpulkan 120 menit durasi belajar tercatat.',
      iconName: 'clock',
      targetValue: 120,
      xpReward: 150,
    ),
  ];
}
