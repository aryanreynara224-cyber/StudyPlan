import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/constants/app_colors.dart';

class AvatarPreset {
  const AvatarPreset({
    required this.token,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final String token;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
}

class StudyPlanAvatar extends StatelessWidget {
  const StudyPlanAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 20,
    this.onTap,
    this.showEditBadge = false,
  });

  final String name;
  final String? photoUrl;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditBadge;

  static const List<AvatarPreset> presets = [
    AvatarPreset(
      token: 'avatar:sprout',
      label: 'Tunas',
      icon: LucideIcons.sprout,
      backgroundColor: Color(0xFFD1FAE5),
      iconColor: AppColors.primaryGreen,
    ),
    AvatarPreset(
      token: 'avatar:flower',
      label: 'Bunga',
      icon: LucideIcons.flower2,
      backgroundColor: Color(0xFFFCE7F3),
      iconColor: Color(0xFFDB2777),
    ),
    AvatarPreset(
      token: 'avatar:sun',
      label: 'Mentari',
      icon: LucideIcons.sun,
      backgroundColor: Color(0xFFFEF3C7),
      iconColor: Color(0xFFD97706),
    ),
    AvatarPreset(
      token: 'avatar:book',
      label: 'Buku',
      icon: LucideIcons.bookOpen,
      backgroundColor: Color(0xFFDBEAFE),
      iconColor: Color(0xFF2563EB),
    ),
    AvatarPreset(
      token: 'avatar:sparkles',
      label: 'Bintang',
      icon: LucideIcons.sparkles,
      backgroundColor: Color(0xFFEDE9FE),
      iconColor: Color(0xFF7C3AED),
    ),
    AvatarPreset(
      token: 'avatar:flame',
      label: 'Api Fokus',
      icon: LucideIcons.flame,
      backgroundColor: Color(0xFFFFEDD5),
      iconColor: AppColors.terracotta,
    ),
    AvatarPreset(
      token: 'avatar:leaf',
      label: 'Daun',
      icon: LucideIcons.leaf,
      backgroundColor: Color(0xFFDCFCE7),
      iconColor: AppColors.heroEmerald,
    ),
    AvatarPreset(
      token: 'avatar:gem',
      label: 'Permata',
      icon: LucideIcons.gem,
      backgroundColor: Color(0xFFCFFAFE),
      iconColor: Color(0xFF0891B2),
    ),
  ];

  static final Map<String, Uint8List> _decodedCache = <String, Uint8List>{};

  static AvatarPreset? findPreset(String? value) {
    if (value == null) return null;
    for (final preset in presets) {
      if (preset.token == value) return preset;
    }
    return null;
  }

  static Uint8List? _decodeDataUri(String uri) {
    final cached = _decodedCache[uri];
    if (cached != null) return cached;
    final commaIdx = uri.indexOf(',');
    if (commaIdx < 0) return null;
    try {
      final bytes = base64Decode(uri.substring(commaIdx + 1));
      if (_decodedCache.length >= 20) {
        _decodedCache.remove(_decodedCache.keys.first);
      }
      _decodedCache[uri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _buildInitials() {
    final initials = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : 'S';
    return Container(
      color: AppColors.lightGreen,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.primaryGreen,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }

  Widget _buildContent() {
    final raw = photoUrl?.trim();
    if (raw == null || raw.isEmpty) {
      return _buildInitials();
    }

    final preset = findPreset(raw);
    if (preset != null) {
      return Container(
        color: preset.backgroundColor,
        alignment: Alignment.center,
        child: Icon(
          preset.icon,
          color: preset.iconColor,
          size: radius * 0.95,
        ),
      );
    }

    if (raw.startsWith('data:image/')) {
      final bytes = _decodeDataUri(raw);
      if (bytes != null && bytes.isNotEmpty) {
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _buildInitials(),
        );
      }
      return _buildInitials();
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return Image.network(
        raw,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildInitials(),
      );
    }

    return _buildInitials();
  }

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    Widget avatar = SizedBox(
      width: diameter,
      height: diameter,
      child: ClipOval(child: _buildContent()),
    );

    if (showEditBadge) {
      final badgeSize = (radius * 0.68).clamp(18.0, 26.0);
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                LucideIcons.camera,
                size: badgeSize * 0.52,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (onTap == null) return avatar;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius + 6),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primaryGreen.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: avatar,
      ),
    );
  }
}
