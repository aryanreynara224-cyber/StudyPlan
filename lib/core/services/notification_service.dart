import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/garden_plant.dart';
import '../../data/models/schedule_item.dart';
import '../../data/models/task_item.dart';
import '../../data/models/user_settings.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Future<void>? _initFuture;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'studyplan_reminders',
    'StudyPlan Reminders',
    channelDescription:
        'Pengingat jadwal, tugas, target belajar, dan kebun virtual',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const NotificationDetails _platformDetails = NotificationDetails(
    android: _androidDetails,
  );

  Future<void> initialize() {
    if (_initialized) return Future.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      tz_data.initializeTimeZones();
      final localOffset = DateTime.now().timeZoneOffset;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == localOffset.inMilliseconds) {
          tz.setLocalLocation(loc);
          break;
        }
      }
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  Future<bool> _ensureReady() async {
    if (_initialized) return true;
    if (_initFuture != null) {
      await _initFuture;
    }
    return _initialized;
  }

  Future<bool> requestPermission() async {
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  int _stableId(String prefix, String entityId) {
    return ('$prefix:$entityId').hashCode & 0x7FFFFFFF;
  }

  Future<void> showInstant({
    required String title,
    required String body,
    int? id,
  }) async {
    if (!await _ensureReady()) return;
    try {
      await _plugin.show(
        id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        _platformDetails,
      );
    } catch (e) {
      debugPrint('showInstant error: $e');
    }
  }

  Future<void> scheduleTaskReminder(TaskItem task, UserSettings settings) async {
    if (!await _ensureReady() || !settings.notifyTaskDeadline || task.isCompleted) {
      await cancelTaskReminder(task.id);
      return;
    }
    final remindAt = task.deadline.subtract(const Duration(hours: 2));
    if (!remindAt.isAfter(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        _stableId('task', task.id),
        'Pengingat Deadline Tugas',
        '${task.title} jatuh tempo 2 jam lagi!',
        tz.TZDateTime.from(remindAt, tz.local),
        _platformDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('scheduleTaskReminder error: $e');
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!await _ensureReady()) return;
    try {
      await _plugin.cancel(_stableId('task', taskId));
    } catch (_) {}
  }

  Future<void> scheduleClassReminder(
    ScheduleItem item,
    UserSettings settings,
  ) async {
    if (!await _ensureReady() || !settings.notifySchedule) {
      await cancelScheduleReminder(item.id);
      return;
    }
    final now = DateTime.now();
    var target = DateTime(
      now.year,
      now.month,
      now.day,
      item.startMinutes ~/ 60,
      item.startMinutes % 60,
    ).subtract(const Duration(minutes: 15));

    while (target.weekday != item.weekday || !target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        _stableId('sched', item.id),
        'Jadwal Sebentar Lagi: ${item.subjectName}',
        '${item.room.isNotEmpty ? "Ruang ${item.room} • " : ""}Mulai dalam 15 menit',
        tz.TZDateTime.from(target, tz.local),
        _platformDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('scheduleClassReminder error: $e');
    }
  }

  Future<void> cancelScheduleReminder(String scheduleId) async {
    if (!await _ensureReady()) return;
    try {
      await _plugin.cancel(_stableId('sched', scheduleId));
    } catch (_) {}
  }

  Future<void> schedulePlantCareNotifications(
    GardenPlant plant,
    UserSettings settings,
  ) async {
    if (!await _ensureReady() || plant.isHarvested) return;
    final waterId = _stableId('water', plant.plantId);
    final wiltId = _stableId('wilt', plant.plantId);

    try {
      if (settings.notifyPlantWater && plant.waterLevel > 25) {
        final hoursUntilDry = (plant.waterLevel - 25) / 5.0;
        final waterAt = DateTime.now().add(
          Duration(minutes: (hoursUntilDry * 60).round().clamp(30, 4320)),
        );
        await _plugin.zonedSchedule(
          waterId,
          '${plant.name} Membutuhkan Air',
          'Kebun virtualmu rindu disiram agar tumbuh optimal!',
          tz.TZDateTime.from(waterAt, tz.local),
          _platformDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } else {
        await _plugin.cancel(waterId);
      }

      if (settings.notifyPlantWilt) {
        final wiltAt = plant.lastWateredAt.add(const Duration(hours: 52));
        if (wiltAt.isAfter(DateTime.now())) {
          await _plugin.zonedSchedule(
            wiltId,
            'Peringatan Tanaman Layu!',
            '${plant.name} hampir layu karena belum disiram. Yuk rawat sekarang!',
            tz.TZDateTime.from(wiltAt, tz.local),
            _platformDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      } else {
        await _plugin.cancel(wiltId);
      }
    } catch (e) {
      debugPrint('schedulePlantCare error: $e');
    }
  }

  Future<void> scheduleDailyStudyReminder(UserSettings settings) async {
    if (!await _ensureReady()) return;
    final id = _stableId('study_daily', 'goal');
    if (!settings.notifyStudyGoal) {
      await _plugin.cancel(id);
      return;
    }
    try {
      final now = DateTime.now();
      var target = DateTime(now.year, now.month, now.day, 19, 0);
      if (!target.isAfter(now)) {
        target = target.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id,
        'Waktunya Target Belajar Harian!',
        'Luangkan waktu fokusmu hari ini untuk jaga streak & rawat kebunmu.',
        tz.TZDateTime.from(target, tz.local),
        _platformDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('scheduleDailyStudyReminder error: $e');
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
