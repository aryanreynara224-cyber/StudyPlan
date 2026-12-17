import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../../inventory/views/inventory_screen.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';
import '../viewmodels/garden_viewmodel.dart';
import '../widgets/garden_bottom_dock.dart';
import '../widgets/garden_hud_overlay.dart';
import '../widgets/isometric_garden_canvas.dart';
import 'plant_collection_screen.dart';
import 'plant_detail_sheet.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  GardenToolTab _activeTab = GardenToolTab.seeds;
  String? _selectedItemId;
  int? _selectedPlotIndex;

  Future<void> _handlePlotTap(int plotIndex) async {
    final gardenVm = context.read<GardenViewModel>();
    final inventoryVm = context.read<InventoryViewModel>();

    if (plotIndex >= gardenVm.unlockedPlots) {
      final neededLevel = (plotIndex - 5).clamp(1, 7);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Lahan terbuka gratis di Level $neededLevel melalui produktivitasmu!',
          ),
        ),
      );
      return;
    }

    final existing = gardenVm.plantAtPlot(plotIndex);
    setState(() => _selectedPlotIndex = plotIndex);

    // 1. Empty plot -> plant selected seed or ask user to pick one
    if (existing == null) {
      String? seedToPlant = _selectedItemId;
      final selectedDef =
          seedToPlant != null ? PlantCatalog.findItem(seedToPlant) : null;
      if (selectedDef == null || selectedDef.type != InventoryItemType.seed) {
        final ownedSeeds = inventoryVm.itemsOfType(InventoryItemType.seed);
        if (ownedSeeds.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Belum ada benih di inventory. Selesaikan tugas untuk mendapat benih!',
              ),
            ),
          );
          return;
        }
        seedToPlant = await _pickSeedDialog(ownedSeeds.map((e) => e.itemId).toList());
      }
      if (seedToPlant == null) return;

      final err = await gardenVm.plantSeed(
        plotIndex: plotIndex,
        seedItemId: seedToPlant,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ?? 'Benih berhasil ditanam! Rawat secara berkala.',
            ),
          ),
        );
      }
      return;
    }

    // 2. Occupied plot + active care/pot tool selected -> apply directly
    if (_selectedItemId != null) {
      final def = PlantCatalog.findItem(_selectedItemId!);
      if (def != null) {
        String? err;
        if (def.type == InventoryItemType.wateringTool) {
          err = await gardenVm.waterPlant(
            existing.plantId,
            wateringToolId: def.id,
          );
        } else if (def.type == InventoryItemType.fertilizer) {
          err = await gardenVm.fertilizePlant(existing.plantId, def.id);
        } else if (def.type == InventoryItemType.pot) {
          err = await gardenVm.changePot(existing.plantId, def.id);
        }
        if (mounted &&
            (def.type == InventoryItemType.wateringTool ||
                def.type == InventoryItemType.fertilizer ||
                def.type == InventoryItemType.pot)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err ?? '${def.name} diterapkan!')),
          );
          return;
        }
      }
    }

    // 3. Otherwise open Plant Detail sheet
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PlantDetailSheet(plantId: existing.plantId),
    );
  }

  Future<void> _handleDecorSlotTap(int slotIndex) async {
    final gardenVm = context.read<GardenViewModel>();
    final inventoryVm = context.read<InventoryViewModel>();

    String? decorId = _selectedItemId;
    final def = decorId != null ? PlantCatalog.findItem(decorId) : null;
    if (def == null || def.type != InventoryItemType.decor) {
      final ownedDecor = inventoryVm.itemsOfType(InventoryItemType.decor);
      if (ownedDecor.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Belum ada dekorasi di inventory. Selesaikan tugas untuk mendapat dekorasi!',
            ),
          ),
        );
        return;
      }
      decorId = ownedDecor.first.itemId;
    }

    final chosenDecorId = decorId;
    if (chosenDecorId == null) return;

    final err = await gardenVm.placeDecor(
      decorItemId: chosenDecorId,
      slotIndex: slotIndex,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Dekorasi kebun dipasang!')),
      );
    }
  }

  Future<String?> _pickSeedDialog(List<String> seedIds) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pilih Benih untuk Ditanam',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            ...seedIds.map((id) {
              final item = PlantCatalog.findItem(id);
              final qty = context.read<InventoryViewModel>().quantityOf(id);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Color(item?.primaryHex ?? 0xFF4ADE80).withValues(alpha: 0.2),
                  child: Icon(
                    Icons.eco,
                    color: Color(item?.primaryHex ?? 0xFF244C3B),
                  ),
                ),
                title: Text(item?.name ?? id),
                subtitle: Text(item?.description ?? ''),
                trailing: Text('x$qty'),
                onTap: () => Navigator.pop(ctx, id),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openInventory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const InventoryScreen()),
    );
  }

  void _openCollection() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PlantCollectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gardenVm = context.watch<GardenViewModel>();
    final inventoryVm = context.watch<InventoryViewModel>();
    final profileVm = context.watch<ProfileViewModel>();

    final activePlants = gardenVm.activePlants;
    final thirstyCount =
        activePlants.where((p) => p.needsWater || p.isWilted).length;

    return Scaffold(
      body: Stack(
        children: [
          IsometricGardenCanvas(
            plants: gardenVm.plants,
            decorList: gardenVm.decor,
            unlockedPlots: gardenVm.unlockedPlots,
            selectedPlotIndex: _selectedPlotIndex,
            onPlotTap: _handlePlotTap,
            onDecorSlotTap: _handleDecorSlotTap,
          ),
          GardenHudOverlay(
            level: profileVm.profile?.level ?? 1,
            activeCount: activePlants.length,
            thirstyCount: thirstyCount,
            soundEnabled: profileVm.gardenSoundEnabled,
            onToggleSound: () async {
              final next = !profileVm.gardenSoundEnabled;
              await profileVm.setGardenSoundEnabled(next);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      next
                          ? 'Efek suara kebun diaktifkan.'
                          : 'Efek suara kebun dimatikan.',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
            onOpenInventory: _openInventory,
            onOpenCollection: _openCollection,
            onRefreshSimulation: () async {
              await gardenVm.simulateNow();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Simulasi pertumbuhan real-time diperbarui.'),
                  ),
                );
              }
            },
          ),
          GardenBottomDock(
            activeTab: _activeTab,
            selectedItemId: _selectedItemId,
            inventoryItems: inventoryVm.items,
            onSelectTab: (tab) => setState(() {
              _activeTab = tab;
              _selectedItemId = null;
            }),
            onSelectItem: (id) => setState(() => _selectedItemId = id),
            onOpenInventory: _openInventory,
          ),
        ],
      ),
    );
  }
}
