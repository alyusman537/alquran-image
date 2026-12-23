enum SessionStatus { pending, done }

SessionStatus sessionStatusFromString(String value) {
  return SessionStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => SessionStatus.pending,
  );
}

class KhatamSchedule {
  const KhatamSchedule({
    this.id,
    required this.targetId,
    required this.dayIndex,
    required this.sessionIndex,
    required this.startPage,
    required this.endPage,
    required this.status,
    this.lastReadPage,
  });

  final int? id;
  final int targetId;
  final int dayIndex;
  final int sessionIndex;
  final int startPage;
  final int endPage;
  final SessionStatus status;
  final int? lastReadPage;

  factory KhatamSchedule.fromMap(Map<String, Object?> map) {
    return KhatamSchedule(
      id: map['id'] as int?,
      targetId: map['target_id'] as int,
      dayIndex: map['day_index'] as int,
      sessionIndex: map['session_index'] as int,
      startPage: map['start_page'] as int,
      endPage: map['end_page'] as int,
      status: sessionStatusFromString(map['status'] as String),
      lastReadPage: map['last_read_page'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'target_id': targetId,
      'day_index': dayIndex,
      'session_index': sessionIndex,
      'start_page': startPage,
      'end_page': endPage,
      'status': status.name,
      'last_read_page': lastReadPage,
    };
  }
}
