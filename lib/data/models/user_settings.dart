import 'package:flutter/material.dart';

class UserSettings {
  const UserSettings({
    required this.uid,
    this.themeMode = ThemeMode.light,
    this.use24HourFormat = true,
    this.notifySchedule = true,
    this.notifyTaskDeadline = true,
    this.notifyStudyGoal = true,
    this.notifyPlantWater = true,
    this.notifyPlantWilt = true,
    this.notifyStreakReward = true,
    this.gardenSoundEnabled = true,
    this.statusLabel = 'focus',
    required this.updatedAt,
  });

  final String uid;
  final ThemeMode themeMode;
  final bool use24HourFormat;
  final bool notifySchedule;
  final bool notifyTaskDeadline;
  final bool notifyStudyGoal;
  final bool notifyPlantWater;
  final bool notifyPlantWilt;
  final bool notifyStreakReward;
  final bool gardenSoundEnabled;
  final String statusLabel;
  final DateTime updatedAt;

  UserSettings copyWith({
    ThemeMode? themeMode,
    bool? use24HourFormat,
    bool? notifySchedule,
    bool? notifyTaskDeadline,
    bool? notifyStudyGoal,
    bool? notifyPlantWater,
    bool? notifyPlantWilt,
    bool? notifyStreakReward,
    bool? gardenSoundEnabled,
    String? statusLabel,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      uid: uid,
      themeMode: themeMode ?? this.themeMode,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      notifySchedule: notifySchedule ?? this.notifySchedule,
      notifyTaskDeadline: notifyTaskDeadline ?? this.notifyTaskDeadline,
      notifyStudyGoal: notifyStudyGoal ?? this.notifyStudyGoal,
      notifyPlantWater: notifyPlantWater ?? this.notifyPlantWater,
      notifyPlantWilt: notifyPlantWilt ?? this.notifyPlantWilt,
      notifyStreakReward: notifyStreakReward ?? this.notifyStreakReward,
      gardenSoundEnabled: gardenSoundEnabled ?? this.gardenSoundEnabled,
      statusLabel: statusLabel ?? this.statusLabel,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'themeMode': themeMode.name,
        'use24HourFormat': use24HourFormat ? 1 : 0,
        'notifySchedule': notifySchedule ? 1 : 0,
        'notifyTaskDeadline': notifyTaskDeadline ? 1 : 0,
        'notifyStudyGoal': notifyStudyGoal ? 1 : 0,
        'notifyPlantWater': notifyPlantWater ? 1 : 0,
        'notifyPlantWilt': notifyPlantWilt ? 1 : 0,
        'notifyStreakReward': notifyStreakReward ? 1 : 0,
        'gardenSoundEnabled': gardenSoundEnabled ? 1 : 0,
        'statusLabel': statusLabel,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    bool b(dynamic v, bool fallback) {
      if (v == null) return fallback;
      return v == true || v == 1;
    }

    return UserSettings(
      uid: map['uid'] as String,
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == map['themeMode'],
        orElse: () => ThemeMode.light,
      ),
      use24HourFormat: b(map['use24HourFormat'], true),
      notifySchedule: b(map['notifySchedule'], true),
      notifyTaskDeadline: b(map['notifyTaskDeadline'], true),
      notifyStudyGoal: b(map['notifyStudyGoal'], true),
      notifyPlantWater: b(map['notifyPlantWater'], true),
      notifyPlantWilt: b(map['notifyPlantWilt'], true),
      notifyStreakReward: b(map['notifyStreakReward'], true),
      gardenSoundEnabled: b(map['gardenSoundEnabled'], true),
      statusLabel: (map['statusLabel'] as String?) ?? 'focus',
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
