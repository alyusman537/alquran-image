import '../../core/constants/app_constants.dart';
import '../db/app_database.dart';
import '../models/khatam_schedule.dart';
import '../models/khatam_target.dart';
import '../services/schedule_generator.dart';

class KhatamRepository {
  KhatamRepository({AppDatabase? database, ScheduleGenerator? generator})
      : _database = database ?? AppDatabase.instance,
        _generator = generator ?? const ScheduleGenerator();

  final AppDatabase _database;
  final ScheduleGenerator _generator;

  Future<int> createTarget({
    required int targetDays,
    required int sessionsPerDay,
    required DateTime startDate,
    bool makeActive = true,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();
    late int targetId;

    await db.transaction((txn) async {
      if (makeActive) {
        await txn.update('khatam_target', {'is_active': 0, 'status': 'inactive'},
            where: "status != 'done'");
      }

      targetId = await txn.insert('khatam_target', {
        'start_date': startDate.toIso8601String(),
        'target_days': targetDays,
        'sessions_per_day': sessionsPerDay,
        'total_pages': AppConstants.totalPages,
        'is_active': makeActive ? 1 : 0,
        'status': makeActive ? 'active' : 'inactive',
        'last_read_page': null,
        'created_at': now,
      });

      final entries = _generator.generate(
        targetDays: targetDays,
        sessionsPerDay: sessionsPerDay,
        totalPages: AppConstants.totalPages,
      );

      final batch = txn.batch();
      for (final e in entries) {
        batch.insert('khatam_schedule', {
          'target_id': targetId,
          'day_index': e.dayIndex,
          'session_index': e.sessionIndex,
          'start_page': e.startPage,
          'end_page': e.endPage,
          'status': SessionStatus.pending.name,
          'last_read_page': null,
        });
      }
      await batch.commit(noResult: true);
    });

    return targetId;
  }

  Future<List<KhatamTarget>> getTargets() async {
    final db = await _database.database;
    final rows = await db.query('khatam_target', orderBy: 'is_active DESC, created_at DESC');
    return rows.map(KhatamTarget.fromMap).toList();
  }

  Future<KhatamTarget?> getTargetById(int id) async {
    final db = await _database.database;
    final rows = await db.query('khatam_target', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return KhatamTarget.fromMap(rows.first);
  }

  Future<KhatamTarget?> getActiveTarget() async {
    final db = await _database.database;
    final rows = await db.query(
      'khatam_target',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return KhatamTarget.fromMap(rows.first);
  }

  Future<void> setActiveTarget(int id) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.update('khatam_target', {'is_active': 0, 'status': 'inactive'},
          where: "status != 'done'");
      await txn.update(
        'khatam_target',
        {'is_active': 1, 'status': 'active'},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> deleteTarget(int id) async {
    final db = await _database.database;
    await db.delete('khatam_target', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<KhatamSchedule>> getSchedules(int targetId) async {
    final db = await _database.database;
    final rows = await db.query(
      'khatam_schedule',
      where: 'target_id = ?',
      whereArgs: [targetId],
      orderBy: 'day_index ASC, session_index ASC',
    );
    return rows.map(KhatamSchedule.fromMap).toList();
  }

  Future<KhatamSchedule?> getScheduleById(int id) async {
    final db = await _database.database;
    final rows = await db.query('khatam_schedule', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return KhatamSchedule.fromMap(rows.first);
  }

  Future<List<KhatamSchedule>> getSchedulesByDay(int targetId, int dayIndex) async {
    final db = await _database.database;
    final rows = await db.query(
      'khatam_schedule',
      where: 'target_id = ? AND day_index = ?',
      whereArgs: [targetId, dayIndex],
      orderBy: 'session_index ASC',
    );
    return rows.map(KhatamSchedule.fromMap).toList();
  }

  Future<void> updateScheduleStatus(int scheduleId, SessionStatus status) async {
    final db = await _database.database;
    await db.update(
      'khatam_schedule',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [scheduleId],
    );
  }

  Future<void> setLastReadPage(int targetId, int page) async {
    final db = await _database.database;
    await db.update(
      'khatam_target',
      {'last_read_page': page},
      where: 'id = ?',
      whereArgs: [targetId],
    );
  }

  Future<void> clearLastReadPage(int targetId) async {
    final db = await _database.database;
    await db.update(
      'khatam_target',
      {'last_read_page': null},
      where: 'id = ?',
      whereArgs: [targetId],
    );
  }

  Future<int?> getLastReadPage(int targetId) async {
    final target = await getTargetById(targetId);
    return target?.lastReadPage;
  }

  Future<void> markTargetDone(int targetId) async {
    final db = await _database.database;
    await db.update(
      'khatam_target',
      {'status': TargetStatus.done.name, 'is_active': 0},
      where: 'id = ?',
      whereArgs: [targetId],
    );
  }
}
