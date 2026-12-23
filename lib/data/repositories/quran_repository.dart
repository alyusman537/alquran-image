import '../db/app_database.dart';
import '../models/ayah.dart';
import '../models/surah.dart';

class JuzInfo {
  const JuzInfo({required this.juz, required this.startPage});

  final int juz;
  final int startPage;
}

class PageInfo {
  const PageInfo({
    required this.page,
    required this.surahNumber,
    required this.surahName,
    required this.surahEnglishName,
    required this.juz,
  });

  final int page;
  final int surahNumber;
  final String surahName;
  final String surahEnglishName;
  final int juz;
}

class QuranRepository {
  QuranRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<Surah>> getAllSurahs() async {
    final db = await _database.database;
    final rows = await db.query('surah', orderBy: 'number ASC');
    return rows.map(Surah.fromMap).toList();
  }

  Future<Surah?> getSurahByNumber(int number) async {
    final db = await _database.database;
    final rows = await db.query('surah', where: 'number = ?', whereArgs: [number], limit: 1);
    if (rows.isEmpty) return null;
    return Surah.fromMap(rows.first);
  }

  Future<List<Surah>> searchSurah(String query) async {
    final db = await _database.database;
    final q = query.trim();
    if (q.isEmpty) return getAllSurahs();
    final like = '%$q%';
    final rows = await db.query(
      'surah',
      where: 'CAST(number AS TEXT) LIKE ? OR name LIKE ? OR english_name LIKE ? OR english_name_translation LIKE ?',
      whereArgs: [like, like, like, like],
      orderBy: 'number ASC',
    );
    return rows.map(Surah.fromMap).toList();
  }

  Future<List<JuzInfo>> getJuzList() async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT juz, MIN(page) as start_page FROM ayah GROUP BY juz ORDER BY juz ASC',
    );
    return rows
        .map((r) => JuzInfo(juz: r['juz'] as int, startPage: r['start_page'] as int))
        .toList();
  }

  Future<int?> getJuzStartPage(int juz) async {
    final db = await _database.database;
    final rows = await db.rawQuery('SELECT MIN(page) as start_page FROM ayah WHERE juz = ?', [juz]);
    if (rows.isEmpty) return null;
    return rows.first['start_page'] as int?;
  }

  Future<int?> getSurahStartPage(int surahNumber) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT MIN(page) as start_page FROM ayah WHERE surah_number = ?',
      [surahNumber],
    );
    if (rows.isEmpty) return null;
    return rows.first['start_page'] as int?;
  }

  Future<PageInfo?> getPageInfo(int page) async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT a.page, a.surah_number, a.juz, s.name, s.english_name
      FROM ayah a
      JOIN surah s ON s.number = a.surah_number
      WHERE a.page = ?
      ORDER BY a.number ASC
      LIMIT 1
    ''', [page]);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return PageInfo(
      page: r['page'] as int,
      surahNumber: r['surah_number'] as int,
      surahName: r['name'] as String,
      surahEnglishName: r['english_name'] as String,
      juz: r['juz'] as int,
    );
  }

  Future<List<Ayah>> getAyahsByPage(int page) async {
    final db = await _database.database;
    final rows = await db.query('ayah', where: 'page = ?', whereArgs: [page], orderBy: 'number ASC');
    return rows.map(Ayah.fromMap).toList();
  }
}
