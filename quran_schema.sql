-- SQLite schema untuk aplikasi Al-Quran (Android/iOS)
-- Sumber: quran-uthmani.json (tanpa field text)
-- Generated schema

PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

DROP TABLE IF EXISTS ayah;
DROP TABLE IF EXISTS surah;

CREATE TABLE surah (
    number                  INTEGER PRIMARY KEY, -- 1..114
    name                    TEXT    NOT NULL,    -- nama Arab
    english_name            TEXT    NOT NULL,
    english_name_translation TEXT   NOT NULL,
    revelation_type         TEXT    NOT NULL CHECK (revelation_type IN ('Meccan','Medinan')),
    ayah_count              INTEGER NOT NULL
);

CREATE TABLE ayah (
    number          INTEGER PRIMARY KEY, -- nomor ayat global (1..6236)
    surah_number    INTEGER NOT NULL,
    number_in_surah INTEGER NOT NULL,
    juz             INTEGER NOT NULL,
    manzil          INTEGER NOT NULL,
    page            INTEGER NOT NULL,
    ruku            INTEGER NOT NULL,
    hizb_quarter    INTEGER NOT NULL,
    sajda           INTEGER NOT NULL DEFAULT 0 CHECK (sajda IN (0,1)),
    sajda_id        INTEGER,          -- NULL jika bukan ayat sajdah
    sajda_obligatory INTEGER CHECK (sajda_obligatory IN (0,1)), -- NULL jika bukan ayat sajdah
    sajda_recommended INTEGER CHECK (sajda_recommended IN (0,1)), -- NULL jika bukan ayat sajdah
    FOREIGN KEY (surah_number) REFERENCES surah(number) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE (surah_number, number_in_surah)
);

CREATE INDEX idx_ayah_surah          ON ayah(surah_number);
CREATE INDEX idx_ayah_surah_number   ON ayah(surah_number, number_in_surah);
CREATE INDEX idx_ayah_juz             ON ayah(juz);
CREATE INDEX idx_ayah_page            ON ayah(page);
CREATE INDEX idx_ayah_manzil          ON ayah(manzil);
CREATE INDEX idx_ayah_ruku            ON ayah(ruku);
CREATE INDEX idx_ayah_hizb_quarter   ON ayah(hizb_quarter);
CREATE INDEX idx_ayah_sajda           ON ayah(sajda) WHERE sajda = 1;

COMMIT;
