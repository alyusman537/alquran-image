class Bookmark {
  const Bookmark({
    this.id,
    required this.page,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final int page;
  final String? note;
  final DateTime createdAt;

  factory Bookmark.fromMap(Map<String, Object?> map) {
    return Bookmark(
      id: map['id'] as int?,
      page: map['page'] as int,
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'page': page,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
