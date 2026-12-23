import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/data/db/app_database.dart';
import 'package:khatmilku/data/repositories/khatam_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('KhatamRepository', () {
    late Database db;
    late KhatamRepository repo;

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await AppDatabase.createUserTables(db);
      final appDb = AppDatabase.instance;
      appDb.setTestDatabase(db);
      repo = KhatamRepository(database: appDb);
    });

    tearDown(() async {
      await db.close();
      AppDatabase.instance.setTestDatabase(null);
    });

    test('create target membuat schedule 1..604 dan bisa set aktif tunggal', () async {
      final id1 = await repo.createTarget(targetDays: 30, sessionsPerDay: 4, startDate: DateTime(2026, 1, 1), makeActive: true);
      final id2 = await repo.createTarget(targetDays: 7, sessionsPerDay: 2, startDate: DateTime(2026, 2, 1), makeActive: true);

      final targets = await repo.getTargets();
      expect(targets.length, 2);
      expect(targets.where((t) => t.isActive).length, 1);
      expect(targets.firstWhere((t) => t.isActive).id, id2);

      final schedules = await repo.getSchedules(id1);
      expect(schedules.first.startPage, 1);
      expect(schedules.last.endPage, 604);
      expect(schedules.length, 120);
    });

    test('last read page bisa set, pindah, dan dihapus', () async {
      final id = await repo.createTarget(targetDays: 30, sessionsPerDay: 4, startDate: DateTime(2026, 1, 1));
      expect(await repo.getLastReadPage(id), isNull);

      await repo.setLastReadPage(id, 10);
      expect(await repo.getLastReadPage(id), 10);

      await repo.setLastReadPage(id, 25);
      expect(await repo.getLastReadPage(id), 25);

      await repo.clearLastReadPage(id);
      expect(await repo.getLastReadPage(id), isNull);
    });

    test('delete target menghapus jadwal', () async {
      final id = await repo.createTarget(targetDays: 10, sessionsPerDay: 2, startDate: DateTime(2026, 1, 1));
      expect((await repo.getSchedules(id)).isNotEmpty, true);

      await repo.deleteTarget(id);
      expect(await repo.getTargetById(id), isNull);
      expect((await repo.getSchedules(id)).isEmpty, true);
    });
  });
}
