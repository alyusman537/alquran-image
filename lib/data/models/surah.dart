class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.revelationType,
    required this.ayahCount,
    required this.juz,
  });

  final int number;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final String revelationType;
  final int ayahCount;
  final int juz;

  factory Surah.fromMap(Map<String, Object?> map) {
    return Surah(
      number: map['number'] as int,
      name: map['name'] as String,
      englishName: (map['english_name'] ?? map['englishName']) as String,
      englishNameTranslation:
          (map['english_name_translation'] ?? map['englishNameTranslation']) as String,
      revelationType: (map['revelation_type'] ?? map['revelationType']) as String,
      ayahCount: (map['ayah_count'] ?? map['ayahCount'] ?? 0) as int,
      juz: (map['juz'] ?? 0) as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'number': number,
      'name': name,
      'english_name': englishName,
      'english_name_translation': englishNameTranslation,
      'revelation_type': revelationType,
      'ayah_count': ayahCount,
    };
  }
}
