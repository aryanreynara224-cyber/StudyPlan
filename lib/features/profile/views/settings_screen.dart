import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../shared/widgets/studyplan_avatar.dart';
import '../../authentication/viewmodels/auth_viewmodel.dart';
import '../../calendar/viewmodels/calendar_viewmodel.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../garden/viewmodels/garden_viewmodel.dart';
import '../../inventory/viewmodels/inventory_viewmodel.dart';
import '../../notes/viewmodels/notes_viewmodel.dart';
import '../../schedule/viewmodels/schedule_viewmodel.dart';
import '../../study_goals/viewmodels/study_goals_viewmodel.dart';
import '../../tasks/viewmodels/tasks_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/profile_photo_picker_sheet.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changeProfilePhoto(
    BuildContext context,
    ProfileViewModel profileVm,
  ) async {
    final profile = profileVm.profile;
    if (profile == null) return;
    final selection = await showProfilePhotoPickerSheet(
      context,
      name: profile.fullName,
      currentPhotoUrl: profile.photoUrl,
    );
    if (selection == null || !context.mounted) return;

    await profileVm.updateProfilePhoto(
      selection.cleared ? null : selection.photoUrl,
    );
    if (profileVm.profile != null && context.mounted) {
      context.read<AuthViewModel>().updateCachedProfile(profileVm.profile!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selection.cleared
                ? 'Foto profil dihapus.'
                : 'Foto profil berhasil diperbarui!',
          ),
        ),
      );
    }
  }

  Future<void> _editProfileDialog(
    BuildContext context,
    ProfileViewModel profileVm,
  ) async {
    final profile = profileVm.profile;
    if (profile == null) return;
    final nameCtrl = TextEditingController(text: profile.fullName);
    final userCtrl = TextEditingController(text: profile.username);
    var cat = profile.category;
    String? draftPhotoUrl = profile.photoUrl;
    var clearPhoto = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final previewName =
              nameCtrl.text.trim().isNotEmpty ? nameCtrl.text : profile.fullName;
          final previewPhoto = clearPhoto ? null : draftPhotoUrl;

          Future<void> pickPhoto() async {
            final selection = await showProfilePhotoPickerSheet(
              ctx,
              name: previewName,
              currentPhotoUrl: previewPhoto,
            );
            if (selection == null) return;
            setState(() {
              if (selection.cleared) {
                draftPhotoUrl = null;
                clearPhoto = true;
              } else {
                draftPhotoUrl = selection.photoUrl;
                clearPhoto = false;
              }
            });
          }

          return AlertDialog(
            title: const Text('Edit Profil'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StudyPlanAvatar(
                    name: previewName,
                    photoUrl: previewPhoto,
                    radius: 34,
                    showEditBadge: true,
                    onTap: pickPhoto,
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: pickPhoto,
                    child: const Text('Ubah Foto Profil'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: userCtrl,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: AppStrings.userCategories.contains(cat)
                        ? cat
                        : AppStrings.userCategories.first,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: AppStrings.userCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => cat = v);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true && context.mounted) {
      await profileVm.updateProfileInfo(
        fullName: nameCtrl.text,
        username: userCtrl.text,
        category: cat,
        photoUrl: draftPhotoUrl,
        clearPhotoUrl: clearPhoto,
      );
      if (profileVm.profile != null && context.mounted) {
        context.read<AuthViewModel>().updateCachedProfile(profileVm.profile!);
      }
    }
  }

  Future<void> _showBackupDialog(
    BuildContext context,
    ProfileViewModel profileVm,
  ) async {
    final jsonCtrl = TextEditingController();
    final exported = await profileVm.exportBackupJson();
    jsonCtrl.text = exported;
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backup & Restore Data'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Salin JSON di bawah untuk menyimpan backup, atau tempel JSON backup untuk memulihkan data ke akun ini.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: jsonCtrl,
                maxLines: 7,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonCtrl.text));
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Backup disalin ke clipboard.')),
                );
              }
            },
            child: const Text('Salin'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await profileVm.restoreBackupJson(jsonCtrl.text);
                final uid = profileVm.profile?.uid;
                if (uid != null && context.mounted) {
                  await Future.wait([
                    context.read<ScheduleViewModel>().loadForUser(uid),
                    context.read<TasksViewModel>().loadForUser(uid),
                    context.read<NotesViewModel>().loadForUser(uid),
                    context.read<CalendarViewModel>().loadForUser(uid),
                    context.read<StudyGoalsViewModel>().loadForUser(uid),
                    context.read<GardenViewModel>().loadForUser(uid),
                    context.read<InventoryViewModel>().loadForUser(uid),
                    context.read<DailyQuestViewModel>().loadForUser(uid),
                  ]);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Gagal restore: $e')),
                  );
                }
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    context.read<ScheduleViewModel>().clearSession();
    context.read<TasksViewModel>().clearSession();
    context.read<NotesViewModel>().clearSession();
    context.read<CalendarViewModel>().clearSession();
    context.read<StudyGoalsViewModel>().clearSession();
    context.read<GardenViewModel>().clearSession();
    context.read<InventoryViewModel>().clearSession();
    context.read<DailyQuestViewModel>().clearSession();
    context.read<ProfileViewModel>().clearSession();
    await context.read<AuthViewModel>().logout();
    if (context.mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun & Seluruh Data?'),
        content: const Text(
          'Tindakan ini permanen dan akan menghapus akun beserta seluruh jadwal, tugas, catatan, kebun virtual, dan inventory milik Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await context.read<AuthViewModel>().deleteAccountAndAllData();
      if (ok && context.mounted) {
        context.read<ScheduleViewModel>().clearSession();
        context.read<TasksViewModel>().clearSession();
        context.read<NotesViewModel>().clearSession();
        context.read<CalendarViewModel>().clearSession();
        context.read<StudyGoalsViewModel>().clearSession();
        context.read<GardenViewModel>().clearSession();
        context.read<InventoryViewModel>().clearSession();
        context.read<DailyQuestViewModel>().clearSession();
        context.read<ProfileViewModel>().clearSession();
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileVm = context.watch<ProfileViewModel>();
    final settings = profileVm.settings;
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(LucideIcons.camera),
            title: const Text('Ubah Foto Profil'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _changeProfilePhoto(context, profileVm),
          ),
          ListTile(
            leading: const Icon(LucideIcons.userCog),
            title: const Text('Edit Profil & Kategori'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editProfileDialog(context, profileVm),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Tampilan & Waktu',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.palette),
            title: const Text('Tema Aplikasi'),
            trailing: DropdownButton<ThemeMode>(
              value: settings.themeMode,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: ThemeMode.light, child: Text('Terang')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Gelap (Forest)')),
                DropdownMenuItem(value: ThemeMode.system, child: Text('Sistem')),
              ],
              onChanged: (mode) {
                if (mode != null) {
                  profileVm.updateSettings(settings.copyWith(themeMode: mode));
                }
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(LucideIcons.clock),
            title: const Text('Format Waktu 24 Jam'),
            value: settings.use24HourFormat,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(use24HourFormat: v),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(LucideIcons.volume2),
            title: const Text('Efek Suara Kebun'),
            subtitle: const Text(
              'Putar suara saat menanam, menyiram, memupuk, tumbuh, dan panen',
            ),
            value: settings.gardenSoundEnabled,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(gardenSoundEnabled: v),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text(
                  'Notifikasi Lokal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final ok = await NotificationService.instance
                        .requestPermission();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Izin notifikasi aktif!'
                                : 'Aktifkan izin notifikasi di pengaturan perangkat.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Cek Izin'),
                ),
              ],
            ),
          ),
          SwitchListTile(
            title: const Text('Jadwal Kuliah / Belajar'),
            value: settings.notifySchedule,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifySchedule: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Deadline Tugas'),
            value: settings.notifyTaskDeadline,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifyTaskDeadline: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Pengingat Target Belajar'),
            value: settings.notifyStudyGoal,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifyStudyGoal: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Siram Tanaman Kebun'),
            value: settings.notifyPlantWater,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifyPlantWater: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Peringatan Tanaman Layu'),
            value: settings.notifyPlantWilt,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifyPlantWilt: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Streak & Pencapaian'),
            value: settings.notifyStreakReward,
            onChanged: (v) => profileVm.updateSettings(
              settings.copyWith(notifyStreakReward: v),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(LucideIcons.databaseBackup),
            title: const Text('Backup & Restore Data'),
            onTap: () => _showBackupDialog(context, profileVm),
          ),
          ListTile(
            leading: const Icon(LucideIcons.shieldCheck),
            title: const Text('Kebijakan Privasi'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(LucideIcons.logOut, color: AppColors.terracotta),
            title: const Text(
              'Keluar (Logout)',
              style: TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => _logout(context),
          ),
          ListTile(
            leading: const Icon(LucideIcons.trash2, color: AppColors.danger),
            title: const Text(
              'Hapus Akun & Semua Data',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => _confirmDeleteAccount(context),
          ),
        ],
      ),
    );
  }
}
