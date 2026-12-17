import 'package:flutter/material.dart';

/// Core color palette for StudyPlan ("Modern Nature Productivity").
/// Combines the required brand palette with visual cues from the reference UI:
/// - Light dashboard with emerald/forest hero card & crisp white rounded cards
/// - Dark forest tracker mode
/// - Warm cream inventory parchment & terracotta academic planner blocks
class AppColors {
  AppColors._();

  // Brand Core Colors (Mandatory Spec)
  static const Color primaryGreen = Color(0xFF244C3B);
  static const Color lightGreen = Color(0xFFDDECCF);
  static const Color cream = Color(0xFFF5EBD7);
  static const Color accentOrange = Color(0xFFE6A65D);
  static const Color white = Color(0xFFFFFFFF);

  // Extended Visual Match Palette
  static const Color heroEmerald = Color(0xFF1B8A4B);
  static const Color heroForest = Color(0xFF244C3B);
  static const Color mintBackground = Color(0xFFF3F9F4);
  static const Color cardBorderLight = Color(0xFFE2ECE4);

  // Dark Forest Mode (matching Grade Tracker visual in reference image)
  static const Color darkBg = Color(0xFF0B1912);
  static const Color darkSurface = Color(0xFF12261C);
  static const Color darkSurfaceElevated = Color(0xFF193527);
  static const Color darkAccentNeon = Color(0xFF4ADE80);

  // Academic Planner (matching Image 2 left)
  static const Color plannerHeaderGreen = Color(0xFF4A6B4E);
  static const Color plannerSubHeader = Color(0xFFE5EFE0);
  static const Color terracotta = Color(0xFFC85A28);
  static const Color warmAmber = Color(0xFFD99B66);
  static const Color warmBrown = Color(0xFF9C6B43);

  // Inventory Parchment (matching Image 2 right)
  static const Color parchmentBg = Color(0xFFF7EFE0);
  static const Color parchmentCard = Color(0xFFEFE3CA);
  static const Color parchmentTile = Color(0xFFE6D5B4);
  static const Color parchmentText = Color(0xFF5A4632);

  // Semantic & Rarity Colors
  static const Color textPrimary = Color(0xFF16271F);
  static const Color textSecondary = Color(0xFF5A6E63);
  static const Color textMuted = Color(0xFF8A9B91);

  static const Color success = Color(0xFF22A06B);
  static const Color warning = Color(0xFFE6A65D);
  static const Color danger = Color(0xFFD94A38);
  static const Color info = Color(0xFF3B82F6);

  // Rarity Colors
  static const Color rarityCommon = Color(0xFF78909C);
  static const Color rarityUncommon = Color(0xFF2E9E5B);
  static const Color rarityRare = Color(0xFF3B82F6);
  static const Color rarityEpic = Color(0xFF8B5CF6);
  static const Color rarityLegendary = Color(0xFFF59E0B);

  // Schedule Block Palette
  static const List<Color> schedulePalette = [
    Color(0xFFD99B66), // Warm Amber
    Color(0xFFC85A28), // Terracotta
    Color(0xFF9C6B43), // Warm Brown
    Color(0xFF244C3B), // Forest Green
    Color(0xFF3A7D5C), // Sage Emerald
    Color(0xFF5B7C99), // Slate Blue
    Color(0xFF8E6C88), // Plum
  ];
}
