import 'dart:convert';

enum ScheduleDayStatus { pending, attended, missed }

class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.uid,
    required this.subjectName,
    required this.instructorName,
    required this.room,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.category,
    required this.colorHex,
    this.statusByDate = const {},
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String subjectName;
  final String instructorName;
  final String room;
  final int weekday; // 1 = Monday .. 7 = Sunday
  final int startMinutes;
  final int endMinutes;
  final String category;
  final int colorHex;
  final Map<String, ScheduleDayStatus> statusByDate;
  final DateTime updatedAt;

  ScheduleDayStatus statusForDate(String dateKey) {
    return statusByDate[dateKey] ?? ScheduleDayStatus.pending;
  }

  ScheduleItem copyWith({
    String? subjectName,
    String? instructorName,
    String? room,
    int? weekday,
    int? startMinutes,
    int? endMinutes,
    String? category,
    int? colorHex,
    Map<String, ScheduleDayStatus>? statusByDate,
    DateTime? updatedAt,
  }) {
    return ScheduleItem(
      id: id,
      uid: uid,
      subjectName: subjectName ?? this.subjectName,
      instructorName: instructorName ?? this.instructorName,
      room: room ?? this.room,
      weekday: weekday ?? this.weekday,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      category: category ?? this.category,
      colorHex: colorHex ?? this.colorHex,
      statusByDate: statusByDate ?? this.statusByDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'subjectName': subjectName,
        'instructorName': instructorName,
        'room': room,
        'weekday': weekday,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'category': category,
        'colorHex': colorHex,
        'statusByDateJson': jsonEncode(
          statusByDate.map((k, v) => MapEntry(k, v.name)),
        ),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ScheduleItem.fromMap(Map<String, dynamic> map) {
    final rawStatus = map['statusByDateJson'];
    final Map<String, ScheduleDayStatus> parsed = {};
    if (rawStatus is String && rawStatus.isNotEmpty) {
      final decoded = jsonDecode(rawStatus) as Map<String, dynamic>;
      decoded.forEach((key, value) {
        parsed[key] = ScheduleDayStatus.values.firstWhere(
          (e) => e.name == value,
          orElse: () => ScheduleDayStatus.pending,
        );
      });
    } else if (map['statusByDate'] is Map) {
      (map['statusByDate'] as Map).forEach((key, value) {
        parsed[key.toString()] = ScheduleDayStatus.values.firstWhere(
          (e) => e.name == value.toString(),
          orElse: () => ScheduleDayStatus.pending,
        );
      });
    }

    return ScheduleItem(
      id: map['id'] as String,
      uid: map['uid'] as String,
      subjectName: (map['subjectName'] as String?) ?? '',
      instructorName: (map['instructorName'] as String?) ?? '',
      room: (map['room'] as String?) ?? '',
      weekday: (map['weekday'] as num?)?.toInt() ?? 1,
      startMinutes: (map['startMinutes'] as num?)?.toInt() ?? 480,
      endMinutes: (map['endMinutes'] as num?)?.toInt() ?? 570,
      category: (map['category'] as String?) ?? 'Kuliah / Pelajaran',
      colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFFD99B66,
      statusByDate: parsed,
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
