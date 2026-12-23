import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/db/app_database.dart';

class ThemeController {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  static const String _tableName = 'app_preferences';
  static const String _keyThemeMode = 'theme_mode';

  final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  Future<void> _ensureTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableName (
        pref_key TEXT PRIMARY KEY,
        pref_value TEXT NOT NULL
      )
    ''');
  }

  Future<void> load() async {
    final db = await AppDatabase.instance.database;
    await _ensureTable(db);

    final rows = await db.query(
      _tableName,
      columns: ['pref_value'],
      where: 'pref_key = ?',
      whereArgs: [_keyThemeMode],
      limit: 1,
    );

    if (rows.isEmpty) {
      mode.value = ThemeMode.system;
      return;
    }

    final raw = rows.first['pref_value'] as String?;
    mode.value = _decodeThemeMode(raw);
  }

  Future<void> setMode(ThemeMode newMode) async {
    mode.value = newMode;

    final db = await AppDatabase.instance.database;
    await _ensureTable(db);

    await db.insert(
      _tableName,
      <String, Object?>{
        'pref_key': _keyThemeMode,
        'pref_value': _encodeThemeMode(newMode),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  String _encodeThemeMode(ThemeMode value) {
    switch (value) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _decodeThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}