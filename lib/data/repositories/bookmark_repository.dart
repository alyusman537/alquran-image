import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/bookmark.dart';

class BookmarkRepository {
  BookmarkRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<Bookmark>> getBookmarks() async {
    final db = await _database.database;
    final rows = await db.query('bookmark', orderBy: 'created_at DESC, page ASC');
    return rows.map(Bookmark.fromMap).toList();
  }

  Future<bool> isBookmarked(int page) async {
    final db = await _database.database;
    final rows = await db.query(
      'bookmark',
      columns: ['id'],
      where: 'page = ?',
      whereArgs: [page],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> addBookmark(int page, {String? note}) async {
    final db = await _database.database;
    await db.insert(
      'bookmark',
      {
        'page': page,
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeBookmark(int page) async {
    final db = await _database.database;
    await db.delete('bookmark', where: 'page = ?', whereArgs: [page]);
  }

  Future<bool> toggleBookmark(int page, {String? note}) async {
    if (await isBookmarked(page)) {
      await removeBookmark(page);
      return false;
    }
    await addBookmark(page, note: note);
    return true;
  }
}
