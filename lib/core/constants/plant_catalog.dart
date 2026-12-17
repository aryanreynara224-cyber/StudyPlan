enum ItemRarity { common, uncommon, rare, epic, legendary }

enum PlantCategory { flower, vegetable, herb, exotic }

class PlantSpecies {
  const PlantSpecies({
    required this.id,
    required this.seedItemId,
    required this.name,
    required this.category,
    required this.rarity,
    required this.growthDurationHours,
    required this.waterIntervalHours,
    required this.harvestXp,
    required this.description,
    required this.primaryHex,
    required this.secondaryHex,
  });

  final String id;
  final String seedItemId;
  final String name;
  final PlantCategory category;
  final ItemRarity rarity;
  final double growthDurationHours;
  final double waterIntervalHours;
  final int harvestXp;
  final String description;
  final int primaryHex;
  final int secondaryHex;
}

enum InventoryItemType { seed, pot, fertilizer, wateringTool, decor }

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.type,
    required this.rarity,
    required this.description,
    required this.primaryHex,
    this.speciesId,
    this.effectValue = 1.0,
  });

  final String id;
  final String name;
  final InventoryItemType type;
  final ItemRarity rarity;
  final String description;
  final int primaryHex;
  final String? speciesId;
  final double effectValue;
}

class PlantCatalog {
  PlantCatalog._();

  static const List<PlantSpecies> species = [
    PlantSpecies(
      id: 'daisy_sunny',
      seedItemId: 'seed_daisy_sunny',
      name: 'Daisy Mentari',
      category: PlantCategory.flower,
      rarity: ItemRarity.common,
      growthDurationHours: 12,
      waterIntervalHours: 18,
      harvestXp: 60,
      description: 'Bunga ceria yang cepat tumbuh saat jadwal belajarmu teratur.',
      primaryHex: 0xFFFFD54F,
      secondaryHex: 0xFFFFF8E1,
    ),
    PlantSpecies(
      id: 'mint_fresh',
      seedItemId: 'seed_mint_fresh',
      name: 'Daun Mint Segar',
      category: PlantCategory.herb,
      rarity: ItemRarity.common,
      growthDurationHours: 10,
      waterIntervalHours: 16,
      harvestXp: 55,
      description: 'Tanaman herbal aromatik yang menemani sesi fokus harian.',
      primaryHex: 0xFF4ADE80,
      secondaryHex: 0xFFA7F3D0,
    ),
    PlantSpecies(
      id: 'cherry_tomato',
      seedItemId: 'seed_cherry_tomato',
      name: 'Tomat Ceri',
      category: PlantCategory.vegetable,
      rarity: ItemRarity.uncommon,
      growthDurationHours: 20,
      waterIntervalHours: 20,
      harvestXp: 90,
      description: 'Sayuran merah cerah yang berbuah lebat dengan penyiraman rutin.',
      primaryHex: 0xFFEF4444,
      secondaryHex: 0xFFFCA5A5,
    ),
    PlantSpecies(
      id: 'tulip_coral',
      seedItemId: 'seed_tulip_coral',
      name: 'Tulip Koral',
      category: PlantCategory.flower,
      rarity: ItemRarity.uncommon,
      growthDurationHours: 24,
      waterIntervalHours: 22,
      harvestXp: 105,
      description: 'Tulip elegan dengan kelopak koral yang menenangkan mata.',
      primaryHex: 0xFFFB7185,
      secondaryHex: 0xFFFECDD3,
    ),
    PlantSpecies(
      id: 'carrot_gold',
      seedItemId: 'seed_carrot_gold',
      name: 'Wortel Kebun',
      category: PlantCategory.vegetable,
      rarity: ItemRarity.uncommon,
      growthDurationHours: 18,
      waterIntervalHours: 24,
      harvestXp: 85,
      description: 'Umbi renyah simbol ketekunan belajar di balik layar.',
      primaryHex: 0xFFF97316,
      secondaryHex: 0xFFFDBA74,
    ),
    PlantSpecies(
      id: 'lavender_calm',
      seedItemId: 'seed_lavender_calm',
      name: 'Lavender Tenang',
      category: PlantCategory.flower,
      rarity: ItemRarity.rare,
      growthDurationHours: 32,
      waterIntervalHours: 24,
      harvestXp: 150,
      description: 'Bunga ungu harum yang hadir dari konsistensi menyelesaikan tugas.',
      primaryHex: 0xFF8B5CF6,
      secondaryHex: 0xFFDDD6FE,
    ),
    PlantSpecies(
      id: 'strawberry_sweet',
      seedItemId: 'seed_strawberry_sweet',
      name: 'Stroberi Manis',
      category: PlantCategory.vegetable,
      rarity: ItemRarity.rare,
      growthDurationHours: 30,
      waterIntervalHours: 18,
      harvestXp: 145,
      description: 'Buah manis yang memberi kepuasan ekstra saat panen tiba.',
      primaryHex: 0xFFE11D48,
      secondaryHex: 0xFFFDA4AF,
    ),
    PlantSpecies(
      id: 'sakura_mini',
      seedItemId: 'seed_sakura_mini',
      name: 'Bonsai Sakura',
      category: PlantCategory.exotic,
      rarity: ItemRarity.epic,
      growthDurationHours: 48,
      waterIntervalHours: 24,
      harvestXp: 240,
      description: 'Pohon mini berbunga merah muda langka untuk pelajar tekun.',
      primaryHex: 0xFFF472B6,
      secondaryHex: 0xFFFCE7F3,
    ),
    PlantSpecies(
      id: 'golden_lotus',
      seedItemId: 'seed_golden_lotus',
      name: 'Teratai Emas',
      category: PlantCategory.exotic,
      rarity: ItemRarity.legendary,
      growthDurationHours: 64,
      waterIntervalHours: 28,
      harvestXp: 400,
      description: 'Tanaman legendaris simbol puncak fokus dan penguasaan diri.',
      primaryHex: 0xFFF59E0B,
      secondaryHex: 0xFFFEF3C7,
    ),
  ];

  static const List<CatalogItem> items = [
    // Seeds
    CatalogItem(
      id: 'seed_daisy_sunny',
      name: 'Benih Daisy Mentari',
      type: InventoryItemType.seed,
      rarity: ItemRarity.common,
      description: 'Tumbuh dalam 12 jam. Cocok untuk pemula.',
      primaryHex: 0xFFFFD54F,
      speciesId: 'daisy_sunny',
    ),
    CatalogItem(
      id: 'seed_mint_fresh',
      name: 'Benih Daun Mint',
      type: InventoryItemType.seed,
      rarity: ItemRarity.common,
      description: 'Herbal segar, tumbuh dalam 10 jam.',
      primaryHex: 0xFF4ADE80,
      speciesId: 'mint_fresh',
    ),
    CatalogItem(
      id: 'seed_cherry_tomato',
      name: 'Benih Tomat Ceri',
      type: InventoryItemType.seed,
      rarity: ItemRarity.uncommon,
      description: 'Sayuran buah merah, tumbuh dalam 20 jam.',
      primaryHex: 0xFFEF4444,
      speciesId: 'cherry_tomato',
    ),
    CatalogItem(
      id: 'seed_tulip_coral',
      name: 'Benih Tulip Koral',
      type: InventoryItemType.seed,
      rarity: ItemRarity.uncommon,
      description: 'Bunga tulip koral, tumbuh dalam 24 jam.',
      primaryHex: 0xFFFB7185,
      speciesId: 'tulip_coral',
    ),
    CatalogItem(
      id: 'seed_carrot_gold',
      name: 'Benih Wortel Kebun',
      type: InventoryItemType.seed,
      rarity: ItemRarity.uncommon,
      description: 'Sayuran akar oranye, tumbuh dalam 18 jam.',
      primaryHex: 0xFFF97316,
      speciesId: 'carrot_gold',
    ),
    CatalogItem(
      id: 'seed_lavender_calm',
      name: 'Benih Lavender Tenang',
      type: InventoryItemType.seed,
      rarity: ItemRarity.rare,
      description: 'Bunga lavender aromatik, tumbuh dalam 32 jam.',
      primaryHex: 0xFF8B5CF6,
      speciesId: 'lavender_calm',
    ),
    CatalogItem(
      id: 'seed_strawberry_sweet',
      name: 'Benih Stroberi Manis',
      type: InventoryItemType.seed,
      rarity: ItemRarity.rare,
      description: 'Buah stroberi manis, tumbuh dalam 30 jam.',
      primaryHex: 0xFFE11D48,
      speciesId: 'strawberry_sweet',
    ),
    CatalogItem(
      id: 'seed_sakura_mini',
      name: 'Benih Bonsai Sakura',
      type: InventoryItemType.seed,
      rarity: ItemRarity.epic,
      description: 'Tanaman eksotis berbunga pink, 48 jam.',
      primaryHex: 0xFFF472B6,
      speciesId: 'sakura_mini',
    ),
    CatalogItem(
      id: 'seed_golden_lotus',
      name: 'Benih Teratai Emas',
      type: InventoryItemType.seed,
      rarity: ItemRarity.legendary,
      description: 'Benih legendaris paling langka, 64 jam.',
      primaryHex: 0xFFF59E0B,
      speciesId: 'golden_lotus',
    ),

    // Pots
    CatalogItem(
      id: 'pot_terracotta',
      name: 'Pot Terakota Klasik',
      type: InventoryItemType.pot,
      rarity: ItemRarity.common,
      description: 'Pot tanah liat hangat yang ramah untuk semua tanaman.',
      primaryHex: 0xFFC66B44,
    ),
    CatalogItem(
      id: 'pot_ceramic_white',
      name: 'Pot Keramik Putih',
      type: InventoryItemType.pot,
      rarity: ItemRarity.uncommon,
      description: 'Pot minimalis bersih ala taman modern.',
      primaryHex: 0xFFF3F4F6,
    ),
    CatalogItem(
      id: 'pot_pastel_pink',
      name: 'Pot Pastel Blossom',
      type: InventoryItemType.pot,
      rarity: ItemRarity.rare,
      description: 'Pot merah muda lembut yang mempercantik kebun.',
      primaryHex: 0xFFF472B6,
    ),
    CatalogItem(
      id: 'pot_sky_glazed',
      name: 'Pot Glasir Biru',
      type: InventoryItemType.pot,
      rarity: ItemRarity.epic,
      description: 'Pot keramik biru mengilap menjaga kelembapan lebih lama.',
      primaryHex: 0xFF38BDF8,
      effectValue: 1.2,
    ),
    CatalogItem(
      id: 'pot_royal_gold',
      name: 'Pot Emas Lestari',
      type: InventoryItemType.pot,
      rarity: ItemRarity.legendary,
      description: 'Pot mewah berukir emas yang mempercepat pertumbuhan.',
      primaryHex: 0xFFFBBF24,
      effectValue: 1.35,
    ),

    // Fertilizer
    CatalogItem(
      id: 'fert_organic',
      name: 'Pupuk Kompos Alami',
      type: InventoryItemType.fertilizer,
      rarity: ItemRarity.common,
      description: 'Mempercepat pertumbuhan 1.5x selama 12 jam & memulihkan kesehatan.',
      primaryHex: 0xFF65A30D,
      effectValue: 1.5,
    ),
    CatalogItem(
      id: 'fert_bloom_boost',
      name: 'Pupuk Nutrisi Super',
      type: InventoryItemType.fertilizer,
      rarity: ItemRarity.rare,
      description: 'Mempercepat pertumbuhan 2.2x selama 24 jam & +30% kesehatan.',
      primaryHex: 0xFF10B981,
      effectValue: 2.2,
    ),

    // Watering Tools
    CatalogItem(
      id: 'tool_watering_basic',
      name: 'Gembor Air Taman',
      type: InventoryItemType.wateringTool,
      rarity: ItemRarity.common,
      description: 'Mengisi air tanaman +50% dan memulihkan kesegaran.',
      primaryHex: 0xFF38BDF8,
      effectValue: 50,
    ),
    CatalogItem(
      id: 'tool_rain_sprinkler',
      name: 'Sprinkler Embun Pagi',
      type: InventoryItemType.wateringTool,
      rarity: ItemRarity.epic,
      description: 'Mengisi penuh air (100%) dan menyegarkan tanaman layu.',
      primaryHex: 0xFF0EA5E9,
      effectValue: 100,
    ),

    // Decorations
    CatalogItem(
      id: 'decor_stone_lantern',
      name: 'Lentera Batu Taman',
      type: InventoryItemType.decor,
      rarity: ItemRarity.uncommon,
      description: 'Lentera batu tradisional untuk suasana kebun yang damai.',
      primaryHex: 0xFF94A3B8,
    ),
    CatalogItem(
      id: 'decor_wooden_bench',
      name: 'Bangku Kayu Kebun',
      type: InventoryItemType.decor,
      rarity: ItemRarity.rare,
      description: 'Tempat bersantai menikmati bunga bermekaran.',
      primaryHex: 0xFFB45309,
    ),
    CatalogItem(
      id: 'decor_bird_bath',
      name: 'Air Mancur Burung',
      type: InventoryItemType.decor,
      rarity: ItemRarity.epic,
      description: 'Hiasan taman elegan penarik kupu-kupu.',
      primaryHex: 0xFF60A5FA,
    ),
    CatalogItem(
      id: 'decor_fairy_arch',
      name: 'Gapura Bunga Bercahaya',
      type: InventoryItemType.decor,
      rarity: ItemRarity.legendary,
      description: 'Dekorasi kebun legendaris dengan lentera hangat.',
      primaryHex: 0xFFF59E0B,
    ),
  ];

  static PlantSpecies? findSpecies(String id) {
    for (final s in species) {
      if (s.id == id) return s;
    }
    return null;
  }

  static PlantSpecies? findSpeciesBySeed(String seedItemId) {
    for (final s in species) {
      if (s.seedItemId == seedItemId) return s;
    }
    return null;
  }

  static CatalogItem? findItem(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }
}
