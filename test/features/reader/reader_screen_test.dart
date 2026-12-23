import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/data/repositories/bookmark_repository.dart';
import 'package:khatmilku/data/repositories/khatam_repository.dart';
import 'package:khatmilku/data/repositories/quran_repository.dart';
import 'package:khatmilku/features/reader/reader_args.dart';
import 'package:khatmilku/features/reader/reader_screen.dart';

class FakeQuranRepository extends QuranRepository {
  @override
  Future<PageInfo?> getPageInfo(int page) async => PageInfo(
        page: page,
        surahNumber: 1,
        surahName: 'الفاتحة',
        surahEnglishName: 'Al-Fatihah',
        juz: 1,
      );
}

class FakeBookmarkRepository extends BookmarkRepository {
  @override
  Future<bool> isBookmarked(int page) async => false;
}

class FakeKhatamRepository extends KhatamRepository {
  @override
  Future<int?> getLastReadPage(int targetId) async => null;
}

void main() {
  testWidgets('Reader mode jadwal terkunci tidak melewati range', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: ReaderScreen(
        args: const ReaderArgs(
          mode: ReaderMode.schedule,
          initialPage: 2,
          rangeStart: 1,
          rangeEnd: 3,
        ),
        quranRepository: FakeQuranRepository(),
        bookmarkRepository: FakeBookmarkRepository(),
        khatamRepository: FakeKhatamRepository(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('Hal. 2/604'), findsOneWidget);

    final dynamic state = tester.state(find.byType(ReaderScreen)); // ignore: avoid_dynamic_calls
    expect(state.debugGoNext(), isTrue); // -> 3
    await tester.pump();
    expect(find.textContaining('Hal. 3/604'), findsOneWidget);

    expect(state.debugGoNext(), isFalse); // blocked
    await tester.pump();
    expect(find.textContaining('Hal. 3/604'), findsOneWidget);

    expect(state.debugGoPrev(), isTrue); // -> 2
    await tester.pump();
    expect(state.debugGoPrev(), isTrue); // -> 1
    await tester.pump();
    expect(find.textContaining('Hal. 1/604'), findsOneWidget);

    expect(state.debugGoPrev(), isFalse); // blocked
    await tester.pump();
    expect(find.textContaining('Hal. 1/604'), findsOneWidget);
  });
}
