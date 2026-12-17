class StudyNote {
  const StudyNote({
    required this.id,
    required this.uid,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = true,
  });

  final String id;
  final String uid;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  StudyNote copyWith({
    String? title,
    String? content,
    String? category,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return StudyNote(
      id: id,
      uid: uid,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'title': title,
        'content': content,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSynced': isSynced ? 1 : 0,
      };

  factory StudyNote.fromMap(Map<String, dynamic> map) {
    final syncedRaw = map['isSynced'];
    return StudyNote(
      id: map['id'] as String,
      uid: map['uid'] as String,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Catatan Kuliah',
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
      isSynced: syncedRaw == null || syncedRaw == true || syncedRaw == 1,
    );
  }
}
