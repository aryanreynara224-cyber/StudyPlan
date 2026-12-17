import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/plant_catalog.dart';

class InventoryItemArtwork extends StatelessWidget {
  const InventoryItemArtwork({
    super.key,
    required this.item,
    this.size = 42,
  });

  final CatalogItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(item.primaryHex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _iconFor(item.type),
        color: color,
        size: size * 0.56,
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
