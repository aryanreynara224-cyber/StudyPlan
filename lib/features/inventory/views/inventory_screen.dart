import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../garden/viewmodels/garden_viewmodel.dart';
import '../viewmodels/inventory_viewmodel.dart';
import '../widgets/inventory_item_artwork.dart';
import '../widgets/inventory_item_tile.dart';

/// Matches Image 2 Right ("Inventory"):
/// Warm parchment background, rounded cream section cards, and decorative leaf headers.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  void _showItemSheet(
    BuildContext context,
    CatalogItem item,
    int qty,
  ) {
    final gardenVm = context.read<GardenViewModel>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.parchmentBg,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InventoryItemArtwork(item: item, size: 64),
              const SizedBox(height: 10),
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.parchmentText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.rarity.name.toUpperCase()} • Stok: $qty',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.parchmentText),
              ),
              const SizedBox(height: 16),
              if (qty <= 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.parchmentCard,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Stok kosong! Selesaikan tugas atau Quest Harian untuk mendapat hadiah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else if (item.type == InventoryItemType.seed)
                ElevatedButton(
                  onPressed: () {
                    final emptyPlot = List.generate(
                      gardenVm.unlockedPlots,
                      (i) => i,
                    ).where((i) => gardenVm.plantAtPlot(i) == null).firstOrNull;
                    if (emptyPlot == null) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua lahan kebun sedang terisi!'),
                        ),
                      );
                      return;
                    }
                    gardenVm
                        .plantSeed(plotIndex: emptyPlot, seedItemId: item.id)
                        .then((err) {
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ?? '${item.name} ditanam di lahan #${emptyPlot + 1}!',
                            ),
                          ),
                        );
                      }
                    });
                  },
                  child: const Text('Tanam di Lahan Kosong'),
                )
              else if ((item.type == InventoryItemType.wateringTool ||
                      item.type == InventoryItemType.fertilizer ||
                      item.type == InventoryItemType.pot) &&
                  gardenVm.activePlants.isNotEmpty)
                ElevatedButton(
                  onPressed: () async {
                    final target = gardenVm.activePlants.first;
                    String? err;
                    if (item.type == InventoryItemType.wateringTool) {
                      err = await gardenVm.waterPlant(
                        target.plantId,
                        wateringToolId: item.id,
                      );
                    } else if (item.type == InventoryItemType.fertilizer) {
                      err = await gardenVm.fertilizePlant(
                        target.plantId,
                        item.id,
                      );
                    } else {
                      err = await gardenVm.changePot(target.plantId, item.id);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            err ?? '${item.name} digunakan pada ${target.name}!',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text('Gunakan pada ${gardenVm.activePlants.first.name}'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InventoryViewModel>();

    final seeds = PlantCatalog.items
        .where((i) => i.type == InventoryItemType.seed)
        .toList();
    final pots = PlantCatalog.items
        .where((i) => i.type == InventoryItemType.pot)
        .toList();
    final care = PlantCatalog.items
        .where(
          (i) =>
              i.type == InventoryItemType.fertilizer ||
              i.type == InventoryItemType.wateringTool,
        )
        .toList();
    final decor = PlantCatalog.items
        .where((i) => i.type == InventoryItemType.decor)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      appBar: AppBar(
        title: const Text(
          'Inventory Kebun',
          style: TextStyle(color: AppColors.parchmentText),
        ),
        iconTheme: const IconThemeData(color: AppColors.parchmentText),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _SectionCard(
            title: 'Paket Benih',
            items: seeds,
            vm: vm,
            onTapItem: (item, qty) => _showItemSheet(context, item, qty),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Pot Tanaman',
            items: pots,
            vm: vm,
            onTapItem: (item, qty) => _showItemSheet(context, item, qty),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Pupuk & Alat Siram',
            items: care,
            vm: vm,
            onTapItem: (item, qty) => _showItemSheet(context, item, qty),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Dekorasi Kebun',
            items: decor,
            vm: vm,
            onTapItem: (item, qty) => _showItemSheet(context, item, qty),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.items,
    required this.vm,
    required this.onTapItem,
  });

  final String title;
  final List<CatalogItem> items;
  final InventoryViewModel vm;
  final void Function(CatalogItem item, int qty) onTapItem;

  @override
  Widget build(BuildContext context) {
    final ownedUnique = items.where((i) => vm.quantityOf(i.id) > 0).length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.parchmentText.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.leaf,
                size: 16,
                color: AppColors.parchmentText,
              ),
              const SizedBox(width: 8),
              Text(
                '$title ($ownedUnique/${items.length})',
                style: const TextStyle(
                  color: AppColors.parchmentText,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                LucideIcons.leaf,
                size: 16,
                color: AppColors.parchmentText,
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.88,
            ),
            itemCount: items.length,
            itemBuilder: (context, idx) {
              final item = items[idx];
              final qty = vm.quantityOf(item.id);
              return InventoryItemTile(
                item: item,
                quantity: qty,
                onTap: () => onTapItem(item, qty),
              );
            },
          ),
        ],
      ),
    );
  }
}
