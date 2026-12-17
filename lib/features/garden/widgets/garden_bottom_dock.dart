import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/inventory_item.dart';

enum GardenToolTab { seeds, care, pots, decor }

/// Bottom floating palette & category pill bar matching Image 1 Right ("Virtual Garden").
class GardenBottomDock extends StatelessWidget {
  const GardenBottomDock({
    super.key,
    required this.activeTab,
    required this.selectedItemId,
    required this.inventoryItems,
    required this.onSelectTab,
    required this.onSelectItem,
    required this.onOpenInventory,
  });

  final GardenToolTab activeTab;
  final String? selectedItemId;
  final List<InventoryItem> inventoryItems;
  final ValueChanged<GardenToolTab> onSelectTab;
  final ValueChanged<String?> onSelectItem;
  final VoidCallback onOpenInventory;

  List<InventoryItem> _filteredItems() {
    return inventoryItems.where((inv) {
      if (inv.quantity <= 0) return false;
      final def = PlantCatalog.findItem(inv.itemId);
      if (def == null) return false;
      switch (activeTab) {
        case GardenToolTab.seeds:
          return def.type == InventoryItemType.seed;
        case GardenToolTab.care:
          return def.type == InventoryItemType.wateringTool ||
              def.type == InventoryItemType.fertilizer;
        case GardenToolTab.pots:
          return def.type == InventoryItemType.pot;
        case GardenToolTab.decor:
          return def.type == InventoryItemType.decor;
      }
    }).toList();
  }

  String _tabTitle() {
    switch (activeTab) {
      case GardenToolTab.seeds:
        return 'Pilih Benih (Tap lahan kosong untuk menanam)';
      case GardenToolTab.care:
        return 'Perawatan (Tap tanaman untuk menyiram / memupuk)';
      case GardenToolTab.pots:
        return 'Pot Tanaman (Tap tanaman untuk mengganti pot)';
      case GardenToolTab.decor:
        return 'Dekorasi Kebun (Tap slot dekorasi di atas)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems();

    return Positioned(
      left: 12,
      right: 12,
      bottom: 10,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Frosted palette drawer
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4).withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.primaryGreen.withValues(alpha: 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _tabTitle(),
                        style: const TextStyle(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    if (selectedItemId != null)
                      GestureDetector(
                        onTap: () => onSelectItem(null),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            color: AppColors.terracotta,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 62,
                  child: items.isEmpty
                      ? Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Belum ada item. Selesaikan tugas untuk dapat hadiah!',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              TextButton(
                                onPressed: onOpenInventory,
                                child: const Text('Inventory'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final inv = items[idx];
                            final def = PlantCatalog.findItem(inv.itemId)!;
                            final selected = selectedItemId == inv.itemId;
                            return GestureDetector(
                              onTap: () => onSelectItem(
                                selected ? null : inv.itemId,
                              ),
                              child: Container(
                                width: 64,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.lightGreen
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryGreen
                                        : AppColors.cardBorderLight,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            _iconFor(def.type),
                                            size: 20,
                                            color: Color(def.primaryHex),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            def.name.split(' ').last,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Text(
                                        'x${inv.quantity}',
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Rounded category dock bar matching Image 1 Right
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DockTab(
                  icon: LucideIcons.sprout,
                  label: 'Benih',
                  active: activeTab == GardenToolTab.seeds,
                  onTap: () => onSelectTab(GardenToolTab.seeds),
                ),
                _DockTab(
                  icon: LucideIcons.droplets,
                  label: 'Rawat',
                  active: activeTab == GardenToolTab.care,
                  onTap: () => onSelectTab(GardenToolTab.care),
                ),
                _DockTab(
                  icon: LucideIcons.flower,
                  label: 'Pot',
                  active: activeTab == GardenToolTab.pots,
                  onTap: () => onSelectTab(GardenToolTab.pots),
                ),
                _DockTab(
                  icon: LucideIcons.trees,
                  label: 'Dekor',
                  active: activeTab == GardenToolTab.decor,
                  onTap: () => onSelectTab(GardenToolTab.decor),
                ),
                _DockTab(
                  icon: LucideIcons.backpack,
                  label: 'Tas',
                  active: false,
                  onTap: onOpenInventory,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(InventoryItemType type) {
    switch (type) {
      case InventoryItemType.seed:
        return LucideIcons.sprout;
      case InventoryItemType.pot:
        return LucideIcons.flower;
      case InventoryItemType.fertilizer:
        return LucideIcons.sparkles;
      case InventoryItemType.wateringTool:
        return LucideIcons.droplets;
      case InventoryItemType.decor:
        return LucideIcons.trees;
    }
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.primaryGreen : Colors.white,
            ),
            if (active) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
