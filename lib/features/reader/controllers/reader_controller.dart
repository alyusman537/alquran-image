import 'package:flutter/foundation.dart';

import '../../../data/services/reader_navigation_guard.dart';
import '../reader_args.dart';

class ReaderController extends ChangeNotifier {
  ReaderController(this.args)
      : _currentPage = args.initialPage,
        _guard = args.mode == ReaderMode.schedule
            ? ReaderNavigationGuard.schedule(
                startPage: args.rangeStart ?? args.initialPage,
                endPage: args.rangeEnd ?? args.initialPage,
              )
            : ReaderNavigationGuard.normal() {
    _currentPage = _guard.clamp(_currentPage);
  }

  final ReaderArgs args;
  final ReaderNavigationGuard _guard;
  int _currentPage;

  int get currentPage => _currentPage;
  int get rangeStart => _guard.rangeStart;
  int get rangeEnd => _guard.rangeEnd;
  bool get isSchedule => args.mode == ReaderMode.schedule;

  bool get canNext => _guard.canGoTo(_currentPage + 1);
  bool get canPrev => _guard.canGoTo(_currentPage - 1);

  bool goTo(int page) {
    if (!_guard.canGoTo(page)) return false;
    _currentPage = page;
    notifyListeners();
    return true;
  }

  bool next() {
    final next = _guard.nextPage(_currentPage);
    if (next == null) return false;
    _currentPage = next;
    notifyListeners();
    return true;
  }

  bool prev() {
    final prev = _guard.prevPage(_currentPage);
    if (prev == null) return false;
    _currentPage = prev;
    notifyListeners();
    return true;
  }
}
