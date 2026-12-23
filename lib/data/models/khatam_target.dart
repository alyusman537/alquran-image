enum TargetStatus { active, inactive, done, archived }

TargetStatus targetStatusFromString(String value) {
  return TargetStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => TargetStatus.inactive,
  );
}

class KhatamTarget {
  const KhatamTarget({
    this.id,
    required this.startDate,
    required this.targetDays,
    required this.sessionsPerDay,
    required this.totalPages,
    required this.isActive,
    required this.status,
    this.lastReadPage,
    required this.createdAt,
  });

  final int? id;
  final DateTime startDate;
  final int targetDays;
  final int sessionsPerDay;
  final int totalPages;
  final bool isActive;
  final TargetStatus status;
  final int? lastReadPage;
  final DateTime createdAt;

  factory KhatamTarget.fromMap(Map<String, Object?> map) {
    return KhatamTarget(
      id: map['id'] as int?,
      startDate: DateTime.parse(map['start_date'] as String),
      targetDays: map['target_days'] as int,
      sessionsPerDay: map['sessions_per_day'] as int,
      totalPages: map['total_pages'] as int,
      isActive: (map['is_active'] as int) == 1,
      status: targetStatusFromString(map['status'] as String),
      lastReadPage: map['last_read_page'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'start_date': startDate.toIso8601String(),
      'target_days': targetDays,
      'sessions_per_day': sessionsPerDay,
      'total_pages': totalPages,
      'is_active': isActive ? 1 : 0,
      'status': status.name,
      'last_read_page': lastReadPage,
      'created_at': createdAt.toIso8601String(),
    };
  }

  KhatamTarget copyWith({
    int? id,
    DateTime? startDate,
    int? targetDays,
    int? sessionsPerDay,
    int? totalPages,
    bool? isActive,
    TargetStatus? status,
    Object? lastReadPage = _sentinel,
    DateTime? createdAt,
  }) {
    return KhatamTarget(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      targetDays: targetDays ?? this.targetDays,
      sessionsPerDay: sessionsPerDay ?? this.sessionsPerDay,
      totalPages: totalPages ?? this.totalPages,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      lastReadPage: identical(lastReadPage, _sentinel) ? this.lastReadPage : lastReadPage as int?,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

const Object _sentinel = Object();
