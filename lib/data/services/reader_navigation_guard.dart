import '../../core/constants/app_constants.dart';

enum ReaderNavMode { normal, schedule }

class ReaderNavigationGuard {
  const ReaderNavigationGuard({
    required this.mode,
    this.rangeStart = 1,
    this.rangeEnd = AppConstants.totalPages,
  })  : assert(rangeStart >= 1),
        assert(rangeEnd <= AppConstants.totalPages),
        assert(rangeStart <= rangeEnd);

  final ReaderNavMode mode;
  final int rangeStart;
  final int rangeEnd;

  factory ReaderNavigationGuard.normal() {
    return const ReaderNavigationGuard(
      mode: ReaderNavMode.normal,
      rangeStart: 1,
      rangeEnd: AppConstants.totalPages,
    );
  }

  factory ReaderNavigationGuard.schedule({
    required int startPage,
    required int endPage,
  }) {
    return ReaderNavigationGuard(
      mode: ReaderNavMode.schedule,
      rangeStart: startPage,
      rangeEnd: endPage,
    );
  }

  bool canGoTo(int page) => page >= rangeStart && page <= rangeEnd;

  int? nextPage(int current) {
    final next = current + 1;
    return canGoTo(next) ? next : null;
  }

  int? prevPage(int current) {
    final prev = current - 1;
    return canGoTo(prev) ? prev : null;
  }

  int clamp(int page) {
    if (page < rangeStart) return rangeStart;
    if (page > rangeEnd) return rangeEnd;
    return page;
  }
}
