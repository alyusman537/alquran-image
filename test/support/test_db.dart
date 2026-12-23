import 'package:khatmilku/data/db/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> openTestDb() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
  await AppDatabase.createUserTables(db);
  await _createQuranTables(db);
  AppDatabase.instance.setTestDatabase(db);
  return db;
}

Future<void> seedMinimalQuran(Database db) async {
  // Minimal surah + ayah rows covering pages 1-20 for tests.
  await db.insert('surah', {
    'number': 1,
    'name': 'الفاتحة',
    'englishName': 'Al-Fatihah',
    'englishNameTranslation': 'The Opening',
    'numberOfAyahs': 7,
    'revelationType': 'Meccan',
  });
  await db.insert('surah', {
    'number': 2,
    'name': 'البقرة',
    'englishName': 'Al-Baqarah',
    'englishNameTranslation': 'The Cow',
    'numberOfAyahs': 286,
    'revelationType': 'Medinan',
  });
  for (var page = 1; page <= 20; page++) {
    final surah = page == 1 ? 1 : 2;
    await db.insert('ayah', {
      'number': page,
      'text': 'ayah $page',
      'numberInSurah': page,
      'page': page,
      'surahNumber': surah,
      'juz': 1,
      'manzil': 1,
      'ruku': 1,
      'hizbQuarter': 1,
      'sajda': null,
    });
  }
}

Future<void> _createQuranTables(Database db) async {
  await db.execute('''
    CREATE TABLE surah (
      number INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      englishName TEXT NOT NULL,
      englishNameTranslation TEXT NOT NULL,
      numberOfAyahs INTEGER NOT NULL,
      revelationType TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE ayah (
      number INTEGER PRIMARY KEY,
      text TEXT NOT NULL,
      numberInSurah INTEGER NOT NULL,
      page INTEGER NOT NULL,
      surahNumber INTEGER NOT NULL,
      juz INTEGER NOT NULL,
      manzil INTEGER NOT NULL,
      ruku INTEGER NOT NULL,
      hizbQuarter INTEGER NOT NULL,
      sajda TEXT
    )
  ''');
}

Future<void> closeTestDb(Database db) async {
  await db.close();
  AppDatabase.instance.setTestDatabase(null);
}
