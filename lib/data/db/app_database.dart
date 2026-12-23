import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const int _version = 1;
  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, AppConstants.dbName);

    if (!await File(dbPath).exists()) {
      await _copyBundledDatabase(dbPath);
    }

    final db = await openDatabase(
      dbPath,
      version: _version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createUserTables(db);
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await _createUserTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createUserTables(db);
      },
    );
    return db;
  }

  Future<void> _copyBundledDatabase(String dbPath) async {
    await Directory(p.dirname(dbPath)).create(recursive: true);
    final data = await rootBundle.load(AppConstants.bundledDbAsset);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    await File(dbPath).writeAsBytes(bytes, flush: true);
  }

  static Future<void> createUserTables(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmark (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        page INTEGER NOT NULL UNIQUE,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS khatam_target (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_date TEXT NOT NULL,
        target_days INTEGER NOT NULL,
        sessions_per_day INTEGER NOT NULL,
        total_pages INTEGER NOT NULL DEFAULT ${AppConstants.totalPages},
        is_active INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0,1)),
        status TEXT NOT NULL DEFAULT 'active',
        last_read_page INTEGER,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS khatam_schedule (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        target_id INTEGER NOT NULL,
        day_index INTEGER NOT NULL,
        session_index INTEGER NOT NULL,
        start_page INTEGER NOT NULL,
        end_page INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        last_read_page INTEGER,
        FOREIGN KEY (target_id) REFERENCES khatam_target(id) ON DELETE CASCADE ON UPDATE CASCADE,
        UNIQUE (target_id, day_index, session_index)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS setting (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX IF NOT EXISTS idx_bookmark_page ON bookmark(page)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_target_active ON khatam_target(is_active)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_schedule_target ON khatam_schedule(target_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_schedule_target_day ON khatam_schedule(target_id, day_index)');
  }

  Future<void> _createUserTables(Database db) => createUserTables(db);

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _db = null;
  }

  void setTestDatabase(Database? db) {
    _db = db;
  }

  Future<void> resetUserData() async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        await txn.delete('khatam_schedule');
        await txn.delete('khatam_target');
        await txn.delete('bookmark');
        await txn.delete('setting');
      });
    } catch (e, st) {
      AppLogger.error('Gagal reset data', e, st);
      rethrow;
    }
  }
}
