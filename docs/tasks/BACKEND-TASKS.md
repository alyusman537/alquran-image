# BACKEND / DATA LAYER TASKS — Khatmilku

> Konteks: Khatmilku adalah aplikasi Flutter offline (tanpa server). "Backend" di sini = data layer lokal (SQLite, model, repository, service, notifikasi).
> Sumber: `PRD.md`, `quran.sql` (skema+seed surah/ayah).

---

### BE-001 — Project Setup (Flutter)
Status: DONE
Priority: P0
Depends On: -
Description: Inisialisasi project Flutter, konfigurasi dasar Android/iOS, dan struktur folder.
Implementation:
- `flutter create khatmilku` (atau nama package sesuai konvensi).
- Setup struktur: `lib/core/`, `lib/data/`, `lib/features/`, `lib/shared/`.
- Tambah dependency inti: `sqflite`/`drift`, `path_provider`, `path`, `flutter_local_notifications`, `timezone`, `provider`/`riverpod`/`bloc` (pilih satu state management), `shared_preferences` atau setting via SQLite.
- Konfigurasi `pubspec.yaml` untuk aset.
Acceptance Criteria:
- [ ] Project berjalan di Android dan iOS (debug).
- [ ] Struktur folder terbentuk.
- [ ] Dependency terpasang tanpa konflik.
Files:
- `pubspec.yaml`
- `lib/main.dart`
- `lib/app.dart`
Notes: Tentukan package name & app name "Khatmilku".

---

### BE-002 — Asset & Font Registration
Status: DONE
Priority: P0
Depends On: BE-001
Description: Mendaftarkan aset mushaf PNG, font Amiri Quran, logo, dan DB seed.
Implementation:
- Daftarkan di `pubspec.yaml`:
  - `assets/alquran/` (atau list) untuk `1.png` s.d. `604.png`.
  - `assets/image/logo.png`.
  - `assets/font/Amiri Quran Regular.ttf` (family: `AmiriQuran`).
- Salin `quran.sql` ke `assets/db/quran.sql` (atau bundle `quran.db` prebuilt) untuk inisialisasi metadata.
- Pastikan font family dapat dipakai di `TextStyle`.
Acceptance Criteria:
- [ ] `Image.asset('assets/alquran/1.png')` memuat halaman 1.
- [ ] Logo tampil dari `assets/image/logo.png`.
- [ ] Font Amiri Quran ter-render pada teks Arab.
- [ ] Aset ter-bundle di build Android/iOS.
Files:
- `pubspec.yaml`
- `assets/alquran/*.png`
- `assets/image/logo.png`
- `assets/font/Amiri Quran Regular.ttf`
- `assets/db/quran.sql`
Notes: Konvensi nama file halaman sudah dipastikan: `1.png`..`604.png`.

---

### BE-003 — Database Setup & Migration
Status: DONE
Priority: P0
Depends On: BE-001
Description: Setup SQLite lokal, inisialisasi skema metadata Qur’an, dan migrasi tabel app.
Implementation:
- Buat database helper (open/create, versioning, onCreate/onUpgrade).
- Jalankan `quran.sql` (atau attach prebuilt DB) untuk tabel `surah` dan `ayah` (read-only).
- Buat migrasi tabel app: `bookmark`, `khatam_target`, `khatam_schedule`, `setting`.
- Aktifkan `PRAGMA foreign_keys = ON`.
- Sediakan konstanta `totalPages = 604`.
Acceptance Criteria:
- [ ] DB terbuat saat first launch.
- [ ] Tabel `surah` berisi 114 row, `ayah` berisi 6236 row.
- [ ] Tabel `bookmark`, `khatam_target`, `khatam_schedule`, `setting` terbuat.
- [ ] Migrasi versi berikutnya dapat dijalankan tanpa kehilangan data user.
Files:
- `lib/data/db/app_database.dart`
- `lib/data/db/migrations.dart`
- `assets/db/quran.sql`
Notes: Pisahkan metadata Qur’an (read-only) dari data user; pertimbangkan 2 DB atau 1 DB dengan tabel terpisah.

---

### BE-004 — Domain Models
Status: DONE
Priority: P0
Depends On: BE-003
Description: Definisikan model/domain entity untuk semua data.
Implementation:
- Model: `Surah`, `Ayah`, `Bookmark`, `KhatamTarget`, `KhatamSchedule`, `AppSetting`.
- Enum: `TargetStatus` (active/inactive/done/archived), `SessionStatus` (pending/done).
- Mapping `fromMap`/`toMap` (atau generated).
- `Ayah.sajda` handling (bool + detail sajda id/obligatory/recommended).
Acceptance Criteria:
- [ ] Semua model memiliki mapping ke/dari SQLite row.
- [ ] Field nullable sesuai skema (`note`, `last_read_page`, sajda detail).
- [ ] Unit test mapping dasar lulus.
Files:
- `lib/data/models/surah.dart`
- `lib/data/models/ayah.dart`
- `lib/data/models/bookmark.dart`
- `lib/data/models/khatam_target.dart`
- `lib/data/models/khatam_schedule.dart`
- `lib/data/models/app_setting.dart`

---

### BE-005 — Quran Metadata Repository
Status: DONE
Priority: P0
Depends On: BE-003, BE-004
Description: Query metadata surah/juz/halaman dari tabel `surah` & `ayah`.
Implementation:
- `getAllSurahs()`, `getSurahByNumber(n)`.
- `searchSurah(query)` (match nomor, english_name, english_name_translation, name Arab).
- `getJuzList()` / `getJuzStartPage(juz)` (min page per juz dari ayah).
- `getPageInfo(page)` (surah/juz pada halaman; dari ayah where page = ?).
- `getSurahStartPage(surahNumber)`.
Acceptance Criteria:
- [ ] Daftar 114 surah tampil urut.
- [ ] Pencarian "Al-Baqara"/"baqara"/"2"/nama Arab mengembalikan hasil benar.
- [ ] Juz 1..30 mengembalikan halaman awal yang benar.
- [ ] `getPageInfo(1)` mengembalikan Al-Faatiha juz 1.
Files:
- `lib/data/repositories/quran_repository.dart`

---

### BE-006 — Bookmark Repository
Status: DONE
Priority: P1
Depends On: BE-003, BE-004
Description: CRUD bookmark halaman bacaan biasa.
Implementation:
- `addBookmark(page, note?)`, `removeBookmark(page)`, `toggleBookmark(page)`.
- `getBookmarks()`, `isBookmarked(page)`.
- Enforce UNIQUE(page); handle conflict (toggle).
Acceptance Criteria:
- [ ] Toggle bookmark pada halaman menyimpan/menghapus row.
- [ ] Tidak ada duplikasi page.
- [ ] Daftar bookmark terurut (terbaru/nomor halaman, konsisten).
- [ ] Bookmark tersimpan setelah app restart.
Files:
- `lib/data/repositories/bookmark_repository.dart`

---

### BE-007 — Khatam Target & Schedule Repository
Status: DONE
Priority: P0
Depends On: BE-003, BE-004
Description: CRUD target khatam dan jadwal sesi.
Implementation:
- `createTarget(targetDays, sessionsPerDay, startDate)` + generate & simpan schedule.
- `getTargets()`, `getActiveTarget()`, `getTargetById(id)`.
- `setActiveTarget(id)` (nonaktifkan target aktif lain; hanya 1 aktif).
- `deleteTarget(id)` (hapus jadwal cascade, clear active jika perlu).
- `getSchedules(targetId)`, `getScheduleByDay(targetId, dayIndex)`.
- `updateScheduleStatus(scheduleId, status)`.
- `setLastReadPage(targetId, page)` (manual), `clearLastReadPage(targetId)`.
- `getLastReadPage(targetId)`.
Acceptance Criteria:
- [ ] Bisa buat beberapa target.
- [ ] Hanya satu target `is_active=true` pada satu waktu.
- [ ] Set aktif memindahkan status aktif ke target terpilih.
- [ ] Hapus target menghapus jadwal terkait (cascade).
- [ ] `last_read_page` bisa set, pindah, dan dihapus (nullable).
Files:
- `lib/data/repositories/khatam_repository.dart`

---

### BE-008 — Schedule Generator Service
Status: DONE
Priority: P0
Depends On: BE-004
Description: Generator jadwal khatam deterministik (1..604 tanpa celah/tumpang tindih).
Implementation:
- Input: `targetDays`, `sessionsPerDay`, `totalPages=604`.
- Distribusi sisa hari: `base_day = 604 ~/ targetDays; rem_day = 604 % targetDays`.
- Distribusi sisa sesi per hari: `base_ses = pagesPerDay ~/ sessionsPerDay; rem_ses = pagesPerDay % sessionsPerDay`.
- Output list sesi: `{dayIndex, sessionIndex, startPage, endPage}` berurutan kontigu.
- Validasi input (>=1 hari, >=1 sesi/hari, sessionsPerDay <= pagesPerDay hari terkait atau tangani edge case).
Acceptance Criteria:
- [ ] Total halaman semua sesi = 604, mencakup tepat 1..604.
- [ ] Tidak ada celah/tumpang tindih (sesi berikutnya start = end sebelumnya + 1).
- [ ] Contoh 30 hari/4 sesi: hari 1–4 = 21 hal (6,5,5,5), hari 5–30 = 20 hal (5,5,5,5).
- [ ] Deterministik (input sama → output sama).
- [ ] Unit test untuk beberapa kombinasi (30/4, 7/1, 1/1, 604/1, edge cases).
Files:
- `lib/data/services/schedule_generator.dart`
- `test/data/services/schedule_generator_test.dart`
Notes: Ini logika inti; wajib unit test.

---

### BE-009 — Progress & Resume Service
Status: DONE
Priority: P1
Depends On: BE-007, BE-008
Description: Hitung progres target aktif dan tentukan halaman "lanjutkan bacaan".
Implementation:
- Hitung: halaman selesai, persen, hari ke-x, progres sesi hari ini.
- Tentukan sesi aktif/berikutnya (sesi pending pertama).
- `resolveResumePage(target)`: jika `last_read_page` ada → return itu; jika tidak → start_page sesi aktif/berikutnya; jika target selesai → null/halaman akhir sesuai UX.
- Tandai sesi selesai saat `currentPage == endPage` (atau aksi manual).
- Update status target menjadi `done` saat semua sesi selesai.
Acceptance Criteria:
- [ ] Progres persen akurat terhadap 604 halaman.
- [ ] "Lanjutkan" membuka `last_read_page` bila ada.
- [ ] "Lanjutkan" fallback ke sesi berikutnya bila `last_read_page` null.
- [ ] Status sesi/target diperbarui konsisten.
Files:
- `lib/data/services/khatam_progress_service.dart`
- `test/data/services/khatam_progress_service_test.dart`

---

### BE-010 — Settings Repository
Status: DONE
Priority: P1
Depends On: BE-003, BE-004
Description: Simpan pengaturan app (shortcut surah, preferensi notifikasi).
Implementation:
- Key-value store (tabel `setting`).
- `getShortcutSurahs()` / `setShortcutSurahs(List<int> surahNumbers)` (JSON).
- `getNotificationEnabled()` / `setNotificationEnabled(bool)`.
- `getNotificationTime()` / `setNotificationTime(time)`.
- Default value saat belum ada setting.
Acceptance Criteria:
- [ ] Shortcut surah tersimpan dan ter-load sebagai list nomor surah terurut.
- [ ] Preferensi notifikasi (enabled/time) persisten.
- [ ] Reset data mengembalikan default.
Files:
- `lib/data/repositories/settings_repository.dart`

---

### BE-011 — Notification Service
Status: DONE
Priority: P1
Depends On: BE-007, BE-009, BE-010
Description: Notifikasi lokal pengingat baca untuk target aktif.
Implementation:
- Inisialisasi `flutter_local_notifications` + timezone.
- Minta izin notifikasi (Android 13+ / iOS) saat user mengaktifkan.
- Jadwalkan notifikasi harian pada waktu pilihan user (isi: pengingat khatam + progres/sesi hari ini).
- Batalkan/reschedule saat: target aktif berubah, target dihapus, pengingat dimatikan, waktu berubah.
- Payload/deeplink: buka “Lanjutkan Bacaan” target aktif.
- Handle tap notifikasi saat app foreground/background/terminated.
Acceptance Criteria:
- [ ] Notifikasi muncul pada waktu yang diatur (saat enabled).
- [ ] Tidak ada notifikasi saat disabled atau tidak ada target aktif.
- [ ] Tap notifikasi membuka layar lanjut baca target aktif.
- [ ] Izin ditangani dengan benar (ditolak → setting tetap off + info ke user).
Files:
- `lib/data/services/notification_service.dart`
- `android/app/src/main/AndroidManifest.xml` (permission/receiver)
- `ios/Runner/AppDelegate.swift` (permission)

---

### BE-012 — Reader Navigation Guard (Schedule Lock)
Status: DONE
Priority: P0
Depends On: BE-008
Description: Logika pengunci navigasi halaman pada mode jadwal.
Implementation:
- Fungsi/kelas guard: `canGoToPage(targetPage, rangeStart, rangeEnd)`.
- `nextPage(current, rangeEnd)` / `prevPage(current, rangeStart)` mengembalikan null/blocked bila keluar range.
- Mode biasa: range 1..604.
- Mode jadwal: range `[start_page, end_page]` sesi.
Acceptance Criteria:
- [ ] Mode biasa: next/prev hanya valid di 1..604.
- [ ] Mode jadwal: tidak bisa < start_page atau > end_page.
- [ ] Unit test mencakup batas bawah/atas dan percobaan keluar range.
Files:
- `lib/data/services/reader_navigation_guard.dart`
- `test/data/services/reader_navigation_guard_test.dart`

---

### BE-013 — Data Layer Testing
Status: DONE
Priority: P1
Depends On: BE-005, BE-006, BE-007, BE-008, BE-009, BE-010, BE-012
Description: Unit/integration test untuk data layer kritikal.
Implementation:
- Unit test: schedule generator, navigation guard, progress/resume resolver.
- Integration test (sqflite ffi / in-memory): repository bookmark, target CRUD, active-target constraint, last_read_page set/move/clear.
- Test determinisme jadwal & cakupan 604 halaman.
Acceptance Criteria:
- [ ] Semua test lulus.
- [ ] Kasus edge (1 hari, 604 hari, 1 sesi, banyak sesi) ter-cover.
- [ ] Tidak ada regresi pada constraint satu target aktif.
Files:
- `test/data/services/*.dart`
- `test/data/repositories/*.dart`

---

### BE-014 — Logging & Error Handling
Status: DONE
Priority: P2
Depends On: BE-003
Description: Penanganan error dasar dan logging lokal.
Implementation:
- Wrapper hasil operasi DB (success/failure) untuk error yang bisa ditampilkan.
- Tangani: DB init gagal, aset tidak ditemukan, izin notifikasi ditolak, input target tidak valid.
- Logging debug (print/log) hanya mode debug.
Acceptance Criteria:
- [ ] Error DB/IO tidak crash tanpa pesan.
- [ ] Input tidak valid (targetDays<=0, sessionsPerDay<=0) ditolak dengan pesan jelas.
Files:
- `lib/core/error/app_exception.dart`
- `lib/core/utils/logger.dart`
