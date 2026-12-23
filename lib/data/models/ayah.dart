class Ayah {
  const Ayah({
    required this.number,
    required this.surahNumber,
    required this.numberInSurah,
    required this.juz,
    required this.manzil,
    required this.page,
    required this.ruku,
    required this.hizbQuarter,
    required this.sajda,
    this.sajdaId,
    this.sajdaObligatory,
    this.sajdaRecommended,
  });

  final int number;
  final int surahNumber;
  final int numberInSurah;
  final int juz;
  final int manzil;
  final int page;
  final int ruku;
  final int hizbQuarter;
  final bool sajda;
  final int? sajdaId;
  final bool? sajdaObligatory;
  final bool? sajdaRecommended;

  factory Ayah.fromMap(Map<String, Object?> map) {
    return Ayah(
      number: map['number'] as int,
      surahNumber: (map['surah_number'] ?? map['surahNumber']) as int,
      numberInSurah: (map['number_in_surah'] ?? map['numberInSurah']) as int,
      juz: map['juz'] as int,
      manzil: map['manzil'] as int,
      page: map['page'] as int,
      ruku: map['ruku'] as int,
      hizbQuarter: (map['hizb_quarter'] ?? map['hizbQuarter']) as int,
      sajda: (map['sajda'] as int) == 1,
      sajdaId: map['sajda_id'] as int?,
      sajdaObligatory: map['sajda_obligatory'] == null ? null : (map['sajda_obligatory'] as int) == 1,
      sajdaRecommended: map['sajda_recommended'] == null ? null : (map['sajda_recommended'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'number': number,
      'surah_number': surahNumber,
      'number_in_surah': numberInSurah,
      'juz': juz,
      'manzil': manzil,
      'page': page,
      'ruku': ruku,
      'hizb_quarter': hizbQuarter,
      'sajda': sajda ? 1 : 0,
      'sajda_id': sajdaId,
      'sajda_obligatory': sajdaObligatory == null ? null : (sajdaObligatory! ? 1 : 0),
      'sajda_recommended': sajdaRecommended == null ? null : (sajdaRecommended! ? 1 : 0),
    };
  }
}
