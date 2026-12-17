import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/plant_catalog.dart';
import 'inventory_item_artwork.dart';

/// Square cream/tan tile matching Image 2 Right ("Inventory").
class InventoryItemTile extends StatelessWidget {
  const InventoryItemTile({
    super.key,
    required this.item,
    required this.quantity,
    required this.onTap,
  });

  final CatalogItem item;
  final int quantity;
  final VoidCallback onTap;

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
    final owned = quantity > 0;
    final rarityColor = _rarityColor(item.rarity);

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: owned ? 1.0 : 0.42,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.parchmentTile,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: owned
                  ? rarityColor.withValues(alpha: 0.7)
                  : AppColors.parchmentText.withValues(alpha: 0.15),
              width: owned ? 1.8 : 1,
            ),
            boxShadow: owned
                ? [
                    BoxShadow(
                      color: AppColors.parchmentText.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InventoryItemArtwork(item: item, size: 38),
                      const SizedBox(height: 4),
                      Text(
                        item.name.split(' ').take(2).join(' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.parchmentText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 5,
                left: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: rarityColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: owned
                        ? AppColors.primaryGreen
                        : AppColors.parchmentText.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'x$quantity',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
