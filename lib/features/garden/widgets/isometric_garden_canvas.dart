import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/garden_decor.dart';
import '../../../data/models/garden_plant.dart';
import 'plant_illustration.dart';

/// Cozy 2.5D Isometric Virtual Garden matching Image 1 Right:
/// - Red-roofed garden greenhouse/shed & cypress trees at top
/// - Cobblestone walkway & lush lawn
/// - 12 interactive wooden/soil garden plots (6 unlocked at start, up to 12 via level)
/// - Placed garden decorations & status badges (water needed, ready to harvest, wilting)
class IsometricGardenCanvas extends StatelessWidget {
  const IsometricGardenCanvas({
    super.key,
    required this.plants,
    required this.decorList,
    required this.unlockedPlots,
    required this.selectedPlotIndex,
    required this.onPlotTap,
    required this.onDecorSlotTap,
  });

  final List<GardenPlant> plants;
  final List<GardenDecor> decorList;
  final int unlockedPlots;
  final int? selectedPlotIndex;
  final ValueChanged<int> onPlotTap;
  final ValueChanged<int> onDecorSlotTap;

  GardenPlant? _plantAt(int idx) {
    for (final p in plants) {
      if (!p.isHarvested && p.plotIndex == idx) return p;
    }
    return null;
  }

  GardenDecor? _decorAt(int slot) {
    for (final d in decorList) {
      if (d.slotIndex == slot) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF7EC878),
            Color(0xFF6BBF65),
            Color(0xFF56AA52),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background scenery: trees, stone path, garden greenhouse
          Positioned.fill(
            child: CustomPaint(painter: _GardenSceneryPainter()),
          ),

          // Scrollable interactive garden layout
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 108, 16, 210),
            child: Column(
              children: [
                // Top cozy greenhouse & decor row
                _GardenHeaderScenery(
                  decorList: decorList,
                  decorAt: _decorAt,
                  onDecorSlotTap: onDecorSlotTap,
                ),
                const SizedBox(height: 16),

                // 3x4 Isometric-styled Wooden Planter Grid (12 plots)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, idx) {
                    final unlocked = idx < unlockedPlots;
                    final plant = _plantAt(idx);
                    final isSelected = selectedPlotIndex == idx;

                    return _PlotTile(
                      plotIndex: idx,
                      unlocked: unlocked,
                      plant: plant,
                      isSelected: isSelected,
                      onTap: () => onPlotTap(idx),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GardenHeaderScenery extends StatelessWidget {
  const _GardenHeaderScenery({
    required this.decorList,
    required this.decorAt,
    required this.onDecorSlotTap,
  });

  final List<GardenDecor> decorList;
  final GardenDecor? Function(int slot) decorAt;
  final ValueChanged<int> onDecorSlotTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _DecorSlotChip(
          slotIndex: 0,
          decor: decorAt(0),
          onTap: () => onDecorSlotTap(0),
        ),
        // Cozy Red-Roofed Garden Shed / Greenhouse matching Image 1 Right
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFDE68A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFD97706), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.home,
                color: Color(0xFFDC2626),
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Rumah Kebun',
                style: TextStyle(
                  color: Color(0xFF78350F),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        _DecorSlotChip(
          slotIndex: 1,
          decor: decorAt(1),
          onTap: () => onDecorSlotTap(1),
        ),
      ],
    );
  }
}

class _DecorSlotChip extends StatelessWidget {
  const _DecorSlotChip({
    required this.slotIndex,
    required this.decor,
    required this.onTap,
  });

  final int slotIndex;
  final GardenDecor? decor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item =
        decor != null ? PlantCatalog.findItem(decor!.decorItemId) : null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 68,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: item != null ? 0.92 : 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item != null ? LucideIcons.sparkles : LucideIcons.plusCircle,
              size: 20,
              color: item != null
                  ? Color(item.primaryHex)
                  : AppColors.primaryGreen,
            ),
            const SizedBox(height: 2),
            Text(
              item != null ? item.name.split(' ').first : 'Dekor',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlotTile extends StatelessWidget {
  const _PlotTile({
    required this.plotIndex,
    required this.unlocked,
    required this.plant,
    required this.isSelected,
    required this.onTap,
  });

  final int plotIndex;
  final bool unlocked;
  final GardenPlant? plant;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final requiredLevel = (plotIndex - 5).clamp(1, 7);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: unlocked
              ? const Color(0xFF8D6E63)
              : const Color(0xFF4E6B4A).withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? AppColors.accentOrange
                : (unlocked
                    ? const Color(0xFFD7CCC8)
                    : Colors.white.withValues(alpha: 0.35)),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Inner soil bed
            if (unlocked)
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6D4C41),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            if (!unlocked)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    LucideIcons.lock,
                    color: Colors.white70,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lv $requiredLevel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ],
              )
            else if (plant == null)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.plus,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tanam',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PlantIllustration(
                    speciesId: plant!.speciesId,
                    stage: plant!.growthStage,
                    potItemId: plant!.potItemId,
                    isWilted: plant!.isWilted,
                    size: 64,
                  ),
                  Text(
                    plant!.name.split(' ').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

            // Status Badges on Top Right of Plot
            if (plant != null && plant!.isReadyToHarvest)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.sparkles,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              )
            else if (plant != null && (plant!.isWilted || plant!.needsWater))
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: plant!.isWilted
                        ? AppColors.danger
                        : const Color(0xFF0EA5E9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    plant!.isWilted
                        ? LucideIcons.alertTriangle
                        : LucideIcons.droplet,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GardenSceneryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Subtle cobblestone garden path down the middle & cypress tree silhouettes
    final pathPaint = Paint()
      ..color = const Color(0xFFD6CFC7).withValues(alpha: 0.25);

    for (double y = 130; y < size.height; y += 54) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.width * 0.5, y),
            width: 34,
            height: 22,
          ),
          const Radius.circular(8),
        ),
        pathPaint,
      );
    }

    // Pine/cypress trees along upper border
    final treePaint = Paint()..color = const Color(0xFF2D6A3E).withValues(alpha: 0.45);
    for (int i = 0; i < 6; i++) {
      final x = (size.width / 6) * i + 26;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 85), width: 32, height: 52),
        treePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
