import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/data/services/schedule_generator.dart';

void main() {
  group('ScheduleGenerator', () {
    const generator = ScheduleGenerator();

    test('30 hari 4 sesi menghasilkan 120 sesi dan mencakup 1..604', () {
      final result = generator.generate(targetDays: 30, sessionsPerDay: 4);

      expect(result.length, 120);
      expect(result.first.startPage, 1);
      expect(result.last.endPage, 604);

      final totalPages = result.fold<int>(0, (sum, e) => sum + e.pages);
      expect(totalPages, 604);

      for (var i = 1; i < result.length; i++) {
        expect(result[i].startPage, result[i - 1].endPage + 1);
      }
    });

    test('distribusi 30 hari 4 sesi sesuai contoh PRD', () {
      final result = generator.generate(targetDays: 30, sessionsPerDay: 4);
      final day1 = result.where((e) => e.dayIndex == 0).toList();
      final day5 = result.where((e) => e.dayIndex == 4).toList();

      expect(day1.map((e) => e.pages).toList(), [6, 5, 5, 5]);
      expect(day1.first.startPage, 1);
      expect(day1.last.endPage, 21);

      expect(day5.map((e) => e.pages).toList(), [5, 5, 5, 5]);
      expect(day5.first.startPage, 85);
      expect(day5.last.endPage, 104);
    });

    test('7 hari 1 sesi mencakup 604 tanpa celah', () {
      final result = generator.generate(targetDays: 7, sessionsPerDay: 1);
      expect(result.length, 7);
      expect(result.first.startPage, 1);
      expect(result.last.endPage, 604);
      final pages = result.map((e) => e.pages).toList();
      expect(pages.reduce((a, b) => a + b), 604);
      expect(pages.reduce((a, b) => a > b ? a : b) - pages.reduce((a, b) => a < b ? a : b) <= 1, true);
    });

    test('1 hari 1 sesi menghasilkan satu rentang penuh', () {
      final result = generator.generate(targetDays: 1, sessionsPerDay: 1);
      expect(result.length, 1);
      expect(result.first.startPage, 1);
      expect(result.first.endPage, 604);
    });

    test('deterministik untuk input sama', () {
      final a = generator.generate(targetDays: 30, sessionsPerDay: 4);
      final b = generator.generate(targetDays: 30, sessionsPerDay: 4);
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].dayIndex, b[i].dayIndex);
        expect(a[i].sessionIndex, b[i].sessionIndex);
        expect(a[i].startPage, b[i].startPage);
        expect(a[i].endPage, b[i].endPage);
      }
    });

    test('input tidak valid melempar error', () {
      expect(() => generator.generate(targetDays: 0, sessionsPerDay: 4), throwsArgumentError);
      expect(() => generator.generate(targetDays: 30, sessionsPerDay: 0), throwsArgumentError);
      expect(() => generator.generate(targetDays: 605, sessionsPerDay: 1), throwsArgumentError);
    });
  });
}
