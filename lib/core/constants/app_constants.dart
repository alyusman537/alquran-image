class AppConstants {
  AppConstants._();

  static const String appName = 'Khatmilku';
  static const int totalPages = 604;
  static const int totalSurahs = 114;
  static const int totalJuz = 30;

  static const String dbName = 'khatmilku.db';
  static const String bundledDbAsset = 'assets/db/quran.db';

  static const String assetQuranPagePath = 'assets/alquran';
  static const String logoAsset = 'assets/image/logo.png';
  static const String arabicFontFamily = 'AmiriQuran';

  static String quranPageAsset(int page) => '$assetQuranPagePath/$page.png';
}
