import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/garden_plant.dart';
import '../viewmodels/garden_viewmodel.dart';
import '../widgets/plant_illustration.dart';

class PlantCollectionScreen extends StatelessWidget {
  const PlantCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gardenVm = context.watch<GardenViewModel>();
    final harvestedSpecies =
        gardenVm.harvestedPlants.map((e) => e.speciesId).toSet();

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      appBar: AppBar(
        title: Text(
          'Koleksi Tanaman (${harvestedSpecies.length}/${PlantCatalog.species.length})',
          style: const TextStyle(color: AppColors.parchmentText),
        ),
        iconTheme: const IconThemeData(color: AppColors.parchmentText),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.88,
        ),
        itemCount: PlantCatalog.species.length,
        itemBuilder: (context, idx) {
          final sp = PlantCatalog.species[idx];
          final unlocked = harvestedSpecies.contains(sp.id);
          final count = gardenVm.harvestedPlants
              .where((p) => p.speciesId == sp.id)
              .length;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.parchmentCard
                  : AppColors.parchmentTile.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: unlocked
                    ? Color(sp.primaryHex)
                    : AppColors.parchmentText.withValues(alpha: 0.15),
                width: unlocked ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: unlocked ? 1.0 : 0.35,
                  child: PlantIllustration(
                    speciesId: sp.id,
                    stage: PlantGrowthStage.bloom,
                    size: 76,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sp.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppColors.parchmentText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? 'Dipanen ${count}x' : 'Belum dipanen',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: unlocked
                        ? AppColors.primaryGreen
                        : AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
