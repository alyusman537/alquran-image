import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/core/router/app_router.dart';
import 'package:khatmilku/data/models/khatam_schedule.dart';
import 'package:khatmilku/data/models/khatam_target.dart';
import 'package:khatmilku/data/models/surah.dart';
import 'package:khatmilku/data/repositories/khatam_repository.dart';
import 'package:khatmilku/data/repositories/quran_repository.dart';
import 'package:khatmilku/data/repositories/settings_repository.dart';
import 'package:khatmilku/features/dashboard/dashboard_screen.dart';

class FakeKhatamRepository extends KhatamRepository {
  FakeKhatamRepository({this.active});
  KhatamTarget? active;

  @override
  Future<KhatamTarget?> getActiveTarget() async => active;

  @override
  Future<List<KhatamSchedule>> getSchedules(int targetId) async => [
        KhatamSchedule(
          id: 1,
          targetId: targetId,
          dayIndex: 1,
          sessionIndex: 1,
          startPage: 1,
          endPage: 20,
          status: SessionStatus.pending,
        ),
      ];

  @override
  Future<int?> getLastReadPage(int targetId) async => null;
}

class FakeQuranRepository extends QuranRepository {
  @override
  Future<Surah?> getSurahByNumber(int number) async => null;
  @override
  Future<int?> getSurahStartPage(int surahNumber) async => null;
}

class FakeSettingsRepository extends SettingsRepository {
  @override
  Future<List<int>> getShortcutSurahs() async => [];
}

void main() {
  testWidgets('Dashboard menampilkan empty state saat belum ada target', (tester) async {
    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: DashboardScreen(
        khatamRepository: FakeKhatamRepository(),
        quranRepository: FakeQuranRepository(),
        settingsRepository: FakeSettingsRepository(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Belum ada target'), findsOneWidget);
    expect(find.text('Buat Jadwal'), findsOneWidget);
    expect(find.text('0 / 604 halaman'), findsOneWidget);
  });

  testWidgets('Dashboard menampilkan progres saat ada target aktif', (tester) async {
    final target = KhatamTarget(
      id: 1,
      targetDays: 10,
      sessionsPerDay: 2,
      totalPages: 604,
      startDate: DateTime(2026, 1, 1),
      isActive: true,
      status: TargetStatus.active,
      createdAt: DateTime(2026, 1, 1),
    );
    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: DashboardScreen(
        khatamRepository: FakeKhatamRepository(active: target),
        quranRepository: FakeQuranRepository(),
        settingsRepository: FakeSettingsRepository(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Target aktif'), findsOneWidget);
    expect(find.text('Lanjutkan Bacaan'), findsOneWidget);
    expect(find.textContaining('/ 604 halaman'), findsOneWidget);
  });
}
