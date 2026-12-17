import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../data/models/reward_drop.dart';

class RewardRevealDialog extends StatefulWidget {
  const RewardRevealDialog({
    super.key,
    required this.reward,
    this.heading = 'Hadiah Tugas Selesai!',
    this.quantity = 1,
  });

  final RewardDrop reward;
  final String heading;
  final int quantity;

  @override
  State<RewardRevealDialog> createState() => _RewardRevealDialogState();
}

class _RewardRevealDialogState extends State<RewardRevealDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _rarityColor(ItemRarity r) {
    switch (r) {
      case ItemRarity.common:
        return AppColors.rarityCommon;
      case ItemRarity.uncommon:
        return AppColors.rarityUncommon;
      case ItemRarity.rare:
        return AppColors.rarityRare;
      case ItemRarity.epic:
        return AppColors.rarityEpic;
      case ItemRarity.legendary:
        return AppColors.rarityLegendary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = PlantCatalog.findItem(widget.reward.itemId);
    final rarityColor = _rarityColor(widget.reward.rarity);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.parchmentBg,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: rarityColor, width: 2.5),
        ),
        child: ScaleTransition(
          scale: _scale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: rarityColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.reward.rarity.name.toUpperCase(),
                  style: TextStyle(
                    color: rarityColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.parchmentCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: rarityColor, width: 2),
                ),
                child: Icon(
                  _iconForItem(item?.type),
                  size: 40,
                  color: Color(item?.primaryHex ?? rarityColor.toARGB32()),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.heading,
                style: const TextStyle(
                  color: AppColors.parchmentText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.quantity > 1
                    ? '${widget.quantity}x ${item?.name ?? widget.reward.itemId}'
                    : (item?.name ?? widget.reward.itemId),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (item != null) ...[
                const SizedBox(height: 6),
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.parchmentText,
                    fontSize: 12.5,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '+${widget.reward.xpGained} XP • Disimpan ke Inventory',
                  style: const TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Klaim Hadiah'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForItem(InventoryItemType? type) {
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
      case null:
        return LucideIcons.gift;
    }
  }
}
