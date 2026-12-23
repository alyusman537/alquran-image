import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/app_setting.dart';

class SettingsRepository {
  SettingsRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<void> setValue(String key, String value) async {
    final db = await _database.database;
    await db.insert(
      'setting',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getValue(String key) async {
    final db = await _database.database;
    final rows = await db.query('setting', where: 'key = ?', whereArgs: [key], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<List<int>> getShortcutSurahs() async {
    final raw = await getValue(SettingKeys.shortcutSurahs);
    if (raw == null || raw.isEmpty) return <int>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <int>[];
    return decoded.map((e) => (e as num).toInt()).toList();
  }

  Future<void> setShortcutSurahs(List<int> surahNumbers) async {
    final unique = <int>[];
    for (final n in surahNumbers) {
      if (!unique.contains(n)) unique.add(n);
    }
    await setValue(SettingKeys.shortcutSurahs, jsonEncode(unique));
  }
}
