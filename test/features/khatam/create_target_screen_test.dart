import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/data/models/khatam_target.dart';
import 'package:khatmilku/data/repositories/khatam_repository.dart';
import 'package:khatmilku/features/khatam/create_target_screen.dart';

class FakeKhatamRepository extends KhatamRepository {
  final List<KhatamTarget> created = [];

  @override
  Future<int> createTarget({
    required int targetDays,
    required int sessionsPerDay,
    required DateTime startDate,
    bool makeActive = true,
  }) async {
    created.add(KhatamTarget(
      id: 1,
      targetDays: targetDays,
      sessionsPerDay: sessionsPerDay,
      totalPages: 604,
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      isActive: makeActive,
      status: TargetStatus.active,
      createdAt: DateTime(2026, 1, 1),
    ));
    return 1;
  }
}

void main() {
  testWidgets('CreateTargetScreen menolak input tidak valid', (tester) async {
    final repo = FakeKhatamRepository();
    await tester.pumpWidget(MaterialApp(home: CreateTargetScreen(repository: repo)));
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).at(0), '0');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.text('Buat Jadwal'), warnIfMissed: false);
    await tester.pump();

    expect(find.text('Masukkan jumlah hari yang valid'), findsOneWidget);
    expect(find.text('Masukkan jumlah sesi yang valid'), findsOneWidget);
    expect(repo.created, isEmpty);
  });
}
