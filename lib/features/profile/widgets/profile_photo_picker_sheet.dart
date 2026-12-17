import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/studyplan_avatar.dart';

class ProfilePhotoSelection {
  const ProfilePhotoSelection({
    this.photoUrl,
    this.cleared = false,
  });

  final String? photoUrl;
  final bool cleared;
}

Future<ProfilePhotoSelection?> showProfilePhotoPickerSheet(
  BuildContext context, {
  required String name,
  String? currentPhotoUrl,
}) {
  return showModalBottomSheet<ProfilePhotoSelection>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ProfilePhotoPickerSheet(
      name: name,
      currentPhotoUrl: currentPhotoUrl,
    ),
  );
}

class _ProfilePhotoPickerSheet extends StatefulWidget {
  const _ProfilePhotoPickerSheet({
    required this.name,
    this.currentPhotoUrl,
  });

  final String name;
  final String? currentPhotoUrl;

  @override
  State<_ProfilePhotoPickerSheet> createState() =>
      _ProfilePhotoPickerSheetState();
}

class _ProfilePhotoPickerSheetState extends State<_ProfilePhotoPickerSheet> {
  static const int _maxBytes = 700 * 1024;
  final _picker = ImagePicker();
  bool _isPicking = false;
  String? _error;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking) return;
    setState(() {
      _isPicking = true;
      _error = null;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 480,
        maxHeight: 480,
        imageQuality: 78,
      );
      if (picked == null) {
        if (mounted) setState(() => _isPicking = false);
        return;
      }

      final bytes = await picked.readAsBytes();
      if (bytes.length > _maxBytes) {
        if (mounted) {
          setState(() {
            _isPicking = false;
            _error = 'Ukuran foto terlalu besar (maks 700 KB). Pilih foto lain.';
          });
        }
        return;
      }

      final ext = picked.path.toLowerCase();
      final mime = ext.endsWith('.png')
          ? 'image/png'
          : (ext.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
      final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';

      if (mounted) {
        Navigator.of(context).pop(ProfilePhotoSelection(photoUrl: dataUri));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPicking = false;
          _error = 'Gagal mengambil foto. Pastikan izin kamera/galeri aktif.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        widget.currentPhotoUrl != null && widget.currentPhotoUrl!.isNotEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StudyPlanAvatar(
                  name: widget.name,
                  photoUrl: widget.currentPhotoUrl,
                  radius: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ubah Foto Profil',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const Text(
                        'Pilih foto dari perangkat atau avatar StudyPlan',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const CircleAvatar(
                backgroundColor: AppColors.lightGreen,
                child: Icon(LucideIcons.image, color: AppColors.primaryGreen),
              ),
              title: const Text('Pilih dari Galeri'),
              subtitle: const Text('Ambil foto dari penyimpanan perangkat'),
              trailing: _isPicking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: _isPicking ? null : () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 6),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const CircleAvatar(
                backgroundColor: AppColors.cream,
                child: Icon(LucideIcons.camera, color: AppColors.terracotta),
              ),
              title: const Text('Ambil Foto (Kamera)'),
              subtitle: const Text('Gunakan kamera untuk foto baru'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _isPicking ? null : () => _pickImage(ImageSource.camera),
            ),
            const SizedBox(height: 16),
            Text(
              'Atau Pilih Avatar StudyPlan',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemCount: StudyPlanAvatar.presets.length,
              itemBuilder: (ctx, idx) {
                final preset = StudyPlanAvatar.presets[idx];
                final selected = widget.currentPhotoUrl == preset.token;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _isPicking
                      ? null
                      : () => Navigator.of(context).pop(
                            ProfilePhotoSelection(photoUrl: preset.token),
                          ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: preset.backgroundColor.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryGreen
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(preset.icon, color: preset.iconColor, size: 24),
                        const SizedBox(height: 4),
                        Text(
                          preset.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 14),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: _isPicking
                    ? null
                    : () => Navigator.of(context).pop(
                          const ProfilePhotoSelection(cleared: true),
                        ),
                icon: const Icon(LucideIcons.trash2, size: 18),
                label: const Text('Hapus Foto Profil'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

