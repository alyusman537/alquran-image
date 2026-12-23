enum ReaderMode { normal, schedule }

class ReaderArgs {
  const ReaderArgs({
    this.mode = ReaderMode.normal,
    this.initialPage = 1,
    this.rangeStart,
    this.rangeEnd,
    this.targetId,
    this.scheduleId,
    this.dayIndex,
    this.sessionIndex,
  });

  final ReaderMode mode;
  final int initialPage;
  final int? rangeStart;
  final int? rangeEnd;
  final int? targetId;
  final int? scheduleId;
  final int? dayIndex;
  final int? sessionIndex;
}
