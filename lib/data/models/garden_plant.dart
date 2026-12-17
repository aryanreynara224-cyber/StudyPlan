enum PlantGrowthStage {
  seed,
  sprout,
  seedling,
  growing,
  mature,
  bloom,
}

extension PlantGrowthStageX on PlantGrowthStage {
  String get label {
    switch (this) {
      case PlantGrowthStage.seed:
        return 'Benih';
      case PlantGrowthStage.sprout:
        return 'Tunas';
      case PlantGrowthStage.seedling:
        return 'Bibit';
      case PlantGrowthStage.growing:
        return 'Berkembang';
      case PlantGrowthStage.mature:
        return 'Dewasa';
      case PlantGrowthStage.bloom:
        return 'Berbunga / Siap Panen';
    }
  }
}

class GardenPlant {
  const GardenPlant({
    required this.plantId,
    required this.uid,
    required this.plotIndex,
    required this.speciesId,
    required this.name,
    required this.plantType,
    required this.growthStage,
    required this.growthProgress,
    required this.waterLevel,
    required this.health,
    required this.plantedAt,
    required this.lastWateredAt,
    required this.lastSimulatedAt,
    this.fertilizedUntil,
    this.fertilizerMultiplier = 1.0,
    this.potItemId = 'pot_terracotta',
    this.isWilted = false,
    this.isHarvested = false,
  });

  final String plantId;
  final String uid;
  final int plotIndex;
  final String speciesId;
  final String name;
  final String plantType;
  final PlantGrowthStage growthStage;
  final double growthProgress; // 0.0 .. 1.0
  final double waterLevel; // 0.0 .. 100.0
  final double health; // 0.0 .. 100.0
  final DateTime plantedAt;
  final DateTime lastWateredAt;
  final DateTime lastSimulatedAt;
  final DateTime? fertilizedUntil;
  final double fertilizerMultiplier;
  final String potItemId;
  final bool isWilted;
  final bool isHarvested;

  bool get isFertilized =>
      fertilizedUntil != null && fertilizedUntil!.isAfter(DateTime.now());

  bool get needsWater => waterLevel < 35.0;

  bool get isReadyToHarvest =>
      !isHarvested && growthProgress >= 1.0 && !isWilted;

  GardenPlant copyWith({
    int? plotIndex,
    PlantGrowthStage? growthStage,
    double? growthProgress,
    double? waterLevel,
    double? health,
    DateTime? lastWateredAt,
    DateTime? lastSimulatedAt,
    DateTime? fertilizedUntil,
    double? fertilizerMultiplier,
    String? potItemId,
    bool? isWilted,
    bool? isHarvested,
    bool clearFertilizer = false,
  }) {
    return GardenPlant(
      plantId: plantId,
      uid: uid,
      plotIndex: plotIndex ?? this.plotIndex,
      speciesId: speciesId,
      name: name,
      plantType: plantType,
      growthStage: growthStage ?? this.growthStage,
      growthProgress: growthProgress ?? this.growthProgress,
      waterLevel: waterLevel ?? this.waterLevel,
      health: health ?? this.health,
      plantedAt: plantedAt,
      lastWateredAt: lastWateredAt ?? this.lastWateredAt,
      lastSimulatedAt: lastSimulatedAt ?? this.lastSimulatedAt,
      fertilizedUntil:
          clearFertilizer ? null : (fertilizedUntil ?? this.fertilizedUntil),
      fertilizerMultiplier: fertilizerMultiplier ?? this.fertilizerMultiplier,
      potItemId: potItemId ?? this.potItemId,
      isWilted: isWilted ?? this.isWilted,
      isHarvested: isHarvested ?? this.isHarvested,
    );
  }

  Map<String, dynamic> toMap() => {
        'plantId': plantId,
        'uid': uid,
        'plotIndex': plotIndex,
        'speciesId': speciesId,
        'name': name,
        'plantType': plantType,
        'growthStage': growthStage.name,
        'growthProgress': growthProgress,
        'waterLevel': waterLevel,
        'health': health,
        'plantedAt': plantedAt.toIso8601String(),
        'lastWateredAt': lastWateredAt.toIso8601String(),
        'lastSimulatedAt': lastSimulatedAt.toIso8601String(),
        'fertilizedUntil': fertilizedUntil?.toIso8601String(),
        'fertilizerMultiplier': fertilizerMultiplier,
        'potItemId': potItemId,
        'isWilted': isWilted ? 1 : 0,
        'isHarvested': isHarvested ? 1 : 0,
      };

  factory GardenPlant.fromMap(Map<String, dynamic> map) {
    final wiltedRaw = map['isWilted'];
    final harvestedRaw = map['isHarvested'];
    return GardenPlant(
      plantId: map['plantId'] as String,
      uid: map['uid'] as String,
      plotIndex: (map['plotIndex'] as num?)?.toInt() ?? 0,
      speciesId: (map['speciesId'] as String?) ?? 'daisy_sunny',
      name: (map['name'] as String?) ?? 'Tanaman',
      plantType: (map['plantType'] as String?) ?? 'flower',
      growthStage: PlantGrowthStage.values.firstWhere(
        (e) => e.name == map['growthStage'],
        orElse: () => PlantGrowthStage.seed,
      ),
      growthProgress: (map['growthProgress'] as num?)?.toDouble() ?? 0.0,
      waterLevel: (map['waterLevel'] as num?)?.toDouble() ?? 100.0,
      health: (map['health'] as num?)?.toDouble() ?? 100.0,
      plantedAt: DateTime.tryParse((map['plantedAt'] as String?) ?? '') ??
          DateTime.now(),
      lastWateredAt:
          DateTime.tryParse((map['lastWateredAt'] as String?) ?? '') ??
              DateTime.now(),
      lastSimulatedAt:
          DateTime.tryParse((map['lastSimulatedAt'] as String?) ?? '') ??
              DateTime.now(),
      fertilizedUntil: map['fertilizedUntil'] != null
          ? DateTime.tryParse(map['fertilizedUntil'].toString())
          : null,
      fertilizerMultiplier:
          (map['fertilizerMultiplier'] as num?)?.toDouble() ?? 1.0,
      potItemId: (map['potItemId'] as String?) ?? 'pot_terracotta',
      isWilted: wiltedRaw == true || wiltedRaw == 1,
      isHarvested: harvestedRaw == true || harvestedRaw == 1,
    );
  }
}
