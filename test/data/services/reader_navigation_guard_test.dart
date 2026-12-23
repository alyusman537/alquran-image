import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/data/services/reader_navigation_guard.dart';

void main() {
  group('ReaderNavigationGuard', () {
    test('mode normal membatasi 1..604', () {
      final guard = ReaderNavigationGuard.normal();
      expect(guard.canGoTo(1), true);
      expect(guard.canGoTo(604), true);
      expect(guard.canGoTo(0), false);
      expect(guard.canGoTo(605), false);
      expect(guard.nextPage(604), isNull);
      expect(guard.prevPage(1), isNull);
      expect(guard.nextPage(1), 2);
      expect(guard.prevPage(2), 1);
    });

    test('mode jadwal mengunci range sesi', () {
      final guard = ReaderNavigationGuard.schedule(startPage: 7, endPage: 14);
      expect(guard.canGoTo(7), true);
      expect(guard.canGoTo(14), true);
      expect(guard.canGoTo(6), false);
      expect(guard.canGoTo(15), false);
      expect(guard.prevPage(7), isNull);
      expect(guard.nextPage(14), isNull);
      expect(guard.nextPage(7), 8);
      expect(guard.prevPage(14), 13);
    });

    test('clamp menjaga halaman tetap di range', () {
      final guard = ReaderNavigationGuard.schedule(startPage: 7, endPage: 14);
      expect(guard.clamp(1), 7);
      expect(guard.clamp(20), 14);
      expect(guard.clamp(10), 10);
    });
  });
}
