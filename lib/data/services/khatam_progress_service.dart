import '../models/khatam_schedule.dart';
import '../models/khatam_target.dart';
import '../repositories/khatam_repository.dart';

class KhatamProgress {
  const KhatamProgress({
    required this.completedPages,
    required this.totalPages,
    required this.percent,
    required this.completedSessions,
    required this.totalSessions,
    required this.currentDayIndex,
    required this.totalDays,
    required this.todayCompletedSessions,
    required this.todayTotalSessions,
  });

  final int completedPages;
  final int totalPages;
  final double percent;
  final int completedSessions;
  final int totalSessions;
  final int currentDayIndex;
  final int totalDays;
  final int todayCompletedSessions;
  final int todayTotalSessions;
}

class ResumeTarget {
  const ResumeTarget({required this.page, required this.schedule});

  final int page;
  final KhatamSchedule schedule;
}

class KhatamProgressService {
  KhatamProgressService({KhatamRepository? repository})
      : _repository = repository ?? KhatamRepository();

  final KhatamRepository _repository;

  Future<KhatamProgress> getProgress(KhatamTarget target) async {
    final schedules = await _repository.getSchedules(target.id!);
    final totalSessions = schedules.length;
    final completedSessions = schedules.where((s) => s.status == SessionStatus.done).length;
    final completedPages = schedules
        .where((s) => s.status == SessionStatus.done)
        .fold<int>(0, (sum, s) => sum + (s.endPage - s.startPage + 1));
    final totalPages = target.totalPages;
    final percent = totalPages == 0 ? 0.0 : (completedPages / totalPages) * 100;

    final now = DateTime.now();
    final dayIndex = _dayIndexFor(target.startDate, now, target.targetDays);
    final todaySchedules = schedules.where((s) => s.dayIndex == dayIndex).toList();
    final todayCompleted = todaySchedules.where((s) => s.status == SessionStatus.done).length;

    return KhatamProgress(
      completedPages: completedPages,
      totalPages: totalPages,
      percent: percent,
      completedSessions: completedSessions,
      totalSessions: totalSessions,
      currentDayIndex: dayIndex,
      totalDays: target.targetDays,
      todayCompletedSessions: todayCompleted,
      todayTotalSessions: todaySchedules.length,
    );
  }

  int _dayIndexFor(DateTime startDate, DateTime now, int totalDays) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(start).inDays;
    if (diff < 0) return 0;
    if (diff >= totalDays) return totalDays - 1;
    return diff;
  }

  Future<ResumeTarget?> resolveResumeTarget(KhatamTarget target) async {
    final schedules = await _repository.getSchedules(target.id!);
    if (schedules.isEmpty) return null;

    final lastRead = target.lastReadPage;
    if (lastRead != null) {
      final match = schedules.where((s) => lastRead >= s.startPage && lastRead <= s.endPage);
      final schedule = match.isNotEmpty
          ? match.first
          : schedules.firstWhere((s) => s.status == SessionStatus.pending, orElse: () => schedules.last);
      return ResumeTarget(page: lastRead, schedule: schedule);
    }

    final nextPending = schedules.where((s) => s.status == SessionStatus.pending);
    final schedule = nextPending.isNotEmpty ? nextPending.first : schedules.last;
    return ResumeTarget(page: schedule.startPage, schedule: schedule);
  }

  Future<void> markSessionDoneIfNeeded(int scheduleId, int currentPage) async {
    final schedule = await _repository.getScheduleById(scheduleId);
    if (schedule == null) return;
    if (currentPage >= schedule.endPage && schedule.status != SessionStatus.done) {
      await _repository.updateScheduleStatus(scheduleId, SessionStatus.done);
      final schedules = await _repository.getSchedules(schedule.targetId);
      final allDone = schedules.every((s) => s.status == SessionStatus.done);
      if (allDone) {
        await _repository.markTargetDone(schedule.targetId);
      }
    }
  }
}
