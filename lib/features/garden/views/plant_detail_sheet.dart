import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/garden_plant.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../viewmodels/garden_viewmodel.dart';
import '../widgets/plant_illustration.dart';

class PlantDetailSheet extends StatelessWidget {
  const PlantDetailSheet({super.key, required this.plantId});

  final String plantId;

  @override
  Widget build(BuildContext context) {
    final gardenVm = context.watch<GardenViewModel>();
    final inventoryVm = context.watch<InventoryViewModel>();
    final plant =
        gardenVm.plants.where((p) => p.plantId == plantId).firstOrNull;

    if (plant == null) {
      return const SizedBox(
        height: 160,
        child: Center(child: Text('Tanaman tidak ditemukan.')),
      );
    }

    final fertilizers = inventoryVm.itemsOfType(InventoryItemType.fertilizer);
    final waterTools = inventoryVm.itemsOfType(InventoryItemType.wateringTool);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PlantIllustration(
                  speciesId: plant.speciesId,
                  stage: plant.growthStage,
                  potItemId: plant.potItemId,
                  isWilted: plant.isWilted,
                  size: 86,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        'Tahap: ${plant.growthStage.label}'
                        '${plant.isWilted ? ' (Layu - Butuh Perawatan!)' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: plant.isWilted
                              ? AppColors.danger
                              : AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (plant.isFertilized)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Pupuk Aktif (${plant.fertilizerMultiplier}x)',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _StatusBar(
              label: 'Pertumbuhan',
              value: plant.growthProgress,
              color: AppColors.heroEmerald,
              text: '${(plant.growthProgress * 100).round()}%',
            ),
            const SizedBox(height: 10),
            _StatusBar(
              label: 'Kelembapan Air',
              value: (plant.waterLevel / 100.0).clamp(0.0, 1.0),
              color: const Color(0xFF0EA5E9),
              text: '${plant.waterLevel.round()}%',
            ),
            const SizedBox(height: 10),
            _StatusBar(
              label: 'Kesehatan Tanaman',
              value: (plant.health / 100.0).clamp(0.0, 1.0),
              color: plant.health > 50 ? AppColors.success : AppColors.danger,
              text: '${plant.health.round()}%',
            ),
            const SizedBox(height: 18),
            if (plant.isReadyToHarvest)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: () async {
                  final xp = await gardenVm.harvestPlant(plant.plantId);
                  if (context.mounted) {
                    Navigator.pop(context);
                    if (xp != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Berhasil memanen ${plant.name}! +$xp XP & masuk ke Koleksi.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(LucideIcons.sparkles),
                label: const Text('Panen Tanaman Sekarang!'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final toolId =
                            waterTools.isNotEmpty ? waterTools.first.itemId : null;
                        final err = await gardenVm.waterPlant(
                          plant.plantId,
                          wateringToolId: toolId,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    '${plant.name} berhasil disiram! +10 XP',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(LucideIcons.droplets, size: 18),
                      label: Text(
                        waterTools.isNotEmpty
                            ? 'Siram (Alat)'
                            : 'Siram Air',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: fertilizers.isEmpty
                          ? null
                          : () async {
                              final err = await gardenVm.fertilizePlant(
                                plant.plantId,
                                fertilizers.first.itemId,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ?? 'Pupuk diberikan! Pertumbuhan dipercepat.',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(LucideIcons.sparkles, size: 18),
                      label: Text(
                        fertilizers.isEmpty
                            ? 'Pupuk (0)'
                            : 'Beri Pupuk',
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.label,
    required this.value,
    required this.color,
    required this.text,
  });

  final String label;
  final double value;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.16),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
