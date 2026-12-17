enum AcademicEventType { exam, academic, personal, seminar }

class AcademicEvent {
  const AcademicEvent({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.eventType,
    required this.colorHex,
    this.isImportant = false,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String description;
  final DateTime dateTime;
  final AcademicEventType eventType;
  final int colorHex;
  final bool isImportant;
  final DateTime updatedAt;

  AcademicEvent copyWith({
    String? title,
    String? description,
    DateTime? dateTime,
    AcademicEventType? eventType,
    int? colorHex,
    bool? isImportant,
    DateTime? updatedAt,
  }) {
    return AcademicEvent(
      id: id,
      uid: uid,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      eventType: eventType ?? this.eventType,
      colorHex: colorHex ?? this.colorHex,
      isImportant: isImportant ?? this.isImportant,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'title': title,
        'description': description,
        'dateTime': dateTime.toIso8601String(),
        'eventType': eventType.name,
        'colorHex': colorHex,
        'isImportant': isImportant ? 1 : 0,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory AcademicEvent.fromMap(Map<String, dynamic> map) {
    final impRaw = map['isImportant'];
    return AcademicEvent(
      id: map['id'] as String,
      uid: map['uid'] as String,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      dateTime: DateTime.tryParse((map['dateTime'] as String?) ?? '') ??
          DateTime.now(),
      eventType: AcademicEventType.values.firstWhere(
        (e) => e.name == map['eventType'],
        orElse: () => AcademicEventType.academic,
      ),
      colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFF244C3B,
      isImportant: impRaw == true || impRaw == 1,
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
