import '../../core/constants/app_constants.dart';

class ScheduleEntry {
  const ScheduleEntry({
    required this.dayIndex,
    required this.sessionIndex,
    required this.startPage,
    required this.endPage,
  });

  final int dayIndex;
  final int sessionIndex;
  final int startPage;
  final int endPage;

  int get pages => endPage - startPage + 1;
}

class ScheduleGenerator {
  const ScheduleGenerator();

  List<ScheduleEntry> generate({
    required int targetDays,
    required int sessionsPerDay,
    int totalPages = AppConstants.totalPages,
  }) {
    if (targetDays <= 0) {
      throw ArgumentError.value(targetDays, 'targetDays', 'Harus lebih dari 0');
    }
    if (sessionsPerDay <= 0) {
      throw ArgumentError.value(sessionsPerDay, 'sessionsPerDay', 'Harus lebih dari 0');
    }
    if (totalPages <= 0) {
      throw ArgumentError.value(totalPages, 'totalPages', 'Harus lebih dari 0');
    }
    if (targetDays > totalPages) {
      throw ArgumentError('Jumlah hari tidak boleh lebih dari total halaman ($totalPages).');
    }
    if (sessionsPerDay > totalPages) {
      throw ArgumentError('Jumlah sesi per hari tidak boleh lebih dari total halaman ($totalPages).');
    }

    final baseDay = totalPages ~/ targetDays;
    final remDay = totalPages % targetDays;
    final result = <ScheduleEntry>[];
    var currentPage = 1;

    for (var day = 0; day < targetDays; day++) {
      final pagesPerDay = baseDay + (day < remDay ? 1 : 0);
      if (pagesPerDay <= 0) continue;

      final actualSessionCount = sessionsPerDay > pagesPerDay ? pagesPerDay : sessionsPerDay;
      final baseSes = pagesPerDay ~/ actualSessionCount;
      final remSes = pagesPerDay % actualSessionCount;

      for (var session = 0; session < actualSessionCount; session++) {
        final pagesThisSession = baseSes + (session < remSes ? 1 : 0);
        if (pagesThisSession <= 0) continue;
        final start = currentPage;
        final end = currentPage + pagesThisSession - 1;
        result.add(
          ScheduleEntry(
            dayIndex: day,
            sessionIndex: session,
            startPage: start,
            endPage: end,
          ),
        );
        currentPage = end + 1;
      }
    }

    if (result.isEmpty || result.last.endPage != totalPages) {
      throw StateError('Gagal menghasilkan jadwal yang valid.');
    }

    return result;
  }
}
