# PRD — Khatmilku (Aplikasi Al-Quran, Flutter)

## 1. Ringkasan
**Khatmilku** adalah aplikasi Al-Quran (Android & iOS, Flutter) untuk membaca mushaf berbasis gambar PNG per halaman (folder `assets/alquran/`) dengan fitur bookmark bacaan biasa, target khatam terjadwal (sesi harian), pelacakan progres, dan notifikasi pengingat.

## 2. Tujuan
- Memudahkan membaca Al-Quran per halaman (mushaf PNG) dengan navigasi swipe alami.
- Membantu menyelesaikan khatam melalui jadwal harian/sesi yang terukur dan terkunci sesuai rencana.
- Memberi akses cepat ke surah favorit dan posisi bacaan terakhir.

## 3. Platform & Stack
- **Framework**: Flutter (1 codebase). **Platform**: Android, iOS. **Orientasi**: Portrait & Landscape.
- **Sumber mushaf**: PNG lokal di `assets/alquran/` (604 halaman), penamaan `1.png` s.d. `604.png`.
- **Metadata Qur’an (lokal)**: SQLite (`quran.sql`), tabel `surah` & `ayah` (read-only) untuk pemetaan surah/juz/halaman & navigasi.
- **Penyimpanan lokal**: SQLite (drift/sqflite) untuk bookmark, target khatam, jadwal, progres, pengaturan.
- **Font**: `assets/font/Amiri Quran Regular.ttf` (didaftarkan di `pubspec.yaml`; untuk teks Arab/basmalah).
- **Logo**: `assets/image/logo.png` (splash/branding).
- **Notifikasi**: notifikasi lokal terjadwal (mis. `flutter_local_notifications` + timezone/scheduling).

## 4. Asumsi & Ketergantungan
- Aset PNG lengkap 604 file (`1.png`–`604.png`), font, dan logo tersedia sesuai path di atas.
- Metadata halaman-surah-juz dari DB SQLite (`quran.sql`).
- Offline-first (tanpa login/server untuk MVP).
- Total halaman mushaf: **604**.

## 5. Fitur Fungsional

### 5.1 Splash Screen
- Tampilkan `assets/image/logo.png` + nama “Khatmilku”, lalu masuk ke Dashboard.
- Durasi singkat / sampai inisialisasi lokal selesai.

### 5.2 Dashboard
1. **Sambutan**: “Assalamu'alaikum, Semangat Khatam!” + teks Arab “بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ” (font Amiri Quran).
2. **Progres target khataman aktif**: kartu progres (hari ke-x dari y, halaman selesai/total 604, persen, progres hari ini per sesi). Jika belum ada target aktif: state kosong + CTA.
3. **Tombol target khataman**: “Buat Jadwal” dan “Lanjutkan Bacaan” (buka halaman terakhir yang ditandai pada target aktif; jika belum ditandai, buka sesi/halaman berikutnya sesuai jadwal).
4. **Navigasi cepat surah**: shortcut surah yang dipilih user (dari Pengaturan); tap membuka halaman awal surah di mode baca biasa.

### 5.3 Baca Al-Quran (Mode Biasa)
- Muat gambar `assets/alquran/<page>.png` (contoh: halaman 1 → `1.png`).
- **Navigasi swipe**: swipe ke kanan = halaman selanjutnya (page+1); swipe ke kiri = halaman sebelumnya (page-1). (Sesuai arah baca mushaf kanan-ke-kiri.)
- **Tampilan gambar**:
  - Portrait: lebar gambar = lebar layar, tinggi otomatis (aspect ratio terjaga).
  - Landscape: lebar gambar = lebar layar, tinggi otomatis (lebih besar dari viewport) sehingga bisa scroll atas-bawah.
- Batas: halaman 1–604.
- Aksi: lompat ke halaman, info halaman/surah/juz saat ini, tambah/hapus bookmark halaman.

### 5.4 Bookmark Halaman (Mode Biasa)
- Simpan bookmark halaman untuk bacaan biasa (terpisah dari target/jadwal).
- Data: `id`, `page`, `note` (opsional), `created_at`. UNIQUE(page) (toggle).
- Daftar bookmark: lihat, lompat ke halaman, hapus.

### 5.5 Target Khatam & Jadwal
- Pengguna bisa **membuat beberapa target** khatam.
- Pengguna bisa **menentukan satu target yang aktif** dan **menghapus target** (dengan konfirmasi; menghapus target menghapus jadwalnya).
- **Buat target** dengan parameter:
  - `target_days` (mis. 30).
  - `sessions_per_day` (mis. 4).
  - `start_date` (default hari ini), `total_pages` = 604.
- **Generasi jadwal (deterministik, 1..604 tertutup tanpa celah/tumpang tindih)**:
  - `base_day = 604 ~/ target_days`, `rem_day = 604 % target_days`; `pages_per_day(i) = base_day + (i < rem_day ? 1 : 0)` (sisa ke hari-hari awal).
  - Untuk tiap hari, `base_ses = pages_per_day ~/ sessions_per_day`, `rem_ses = pages_per_day % sessions_per_day`; `pages_per_session(j) = base_ses + (j < rem_ses ? 1 : 0)` (sisa ke sesi awal).
  - Hasil: tiap hari berisi N sesi dengan rentang `[start_page, end_page]` berurutan & kontigu, total tepat 604.
  - Contoh (30 hari, 4 sesi): hari 1–4 = 21 hal (6,5,5,5), hari 5–30 = 20 hal (5,5,5,5); hari 1 sesi 1 = 1–6, sesi 2 = 7–11, sesi 3 = 12–16, sesi 4 = 17–21.
- Simpan target & seluruh sesi (status: pending/done). Target berstatus aktif/inaktif/selesai.

### 5.6 Baca Mode Jadwal (Terkunci)
- Masuk dari “Lanjutkan Bacaan” / pilih sesi.
- Hanya halaman dalam **rentang sesi terjadwal** yang dapat dibuka.
- Swipe/goto tidak bisa ke < `start_page` atau > `end_page` sesi; percobaan diblok (tanpa pindah, opsional haptic/snackbar singkat).
- Indikator: “Hari X, Sesi Y — Hal. start–end”.
- **Tandai halaman terakhir (khusus target/jadwal, manual)**:
  - User menandai secara manual halaman saat ini sebagai “halaman terakhir”.
  - Hanya **satu** halaman terakhir per target; menandai halaman lain otomatis memindahkan tanda (tanda lama hilang).
  - User bisa **menghapus** tanda halaman terakhir.
  - “Lanjutkan Bacaan” membuka halaman terakhir yang ditandai (jika ada); jika tidak ada, fallback ke awal sesi aktif/berikutnya.
- Sesi ditandai selesai saat mencapai `end_page` (atau konfirmasi manual); progres diperbarui.

### 5.7 Pencarian Surah & Juz
- Halaman pencarian/daftar: tab/filter **Surah** dan **Juz**.
- Cari surah berdasarkan nama (Arab/latin/terjemahan) dan nomor.
- Cari/browse juz (1–30) beserta halaman awal.
- Tap hasil → buka halaman terkait di mode baca biasa.

### 5.8 Pengaturan
- Kelola **navigasi cepat surah** di Dashboard (pilih/tambah/hapus/urutkan shortcut).
- Kelola **notifikasi pengingat** (aktif/nonaktif, waktu pengingat; default disarankan).
- Kelola target: lihat daftar, set aktif, hapus.
- Info aplikasi/versi, reset data lokal (dengan konfirmasi).

### 5.9 Notifikasi Pengingat
- Notifikasi lokal pengingat baca sesuai jadwal target aktif (mis. pengingat harian pada waktu yang dipilih user; isi mengacu pada progres/sesi hari ini).
- Pengingat hanya untuk target yang berstatus aktif.
- Meminta izin notifikasi (Android 13+/iOS) saat user mengaktifkan pengingat.
- Tap notifikasi membuka aplikasi ke “Lanjutkan Bacaan” target aktif.

## 6. Navigasi / Layar (MVP)
1. Splash
2. Dashboard
3. Reader (mode: biasa | jadwal, parameter page/range)
4. Bookmark List
5. Buat/Detail Target Khatam & Jadwal (list target, hari/sesi)
6. Pencarian Surah & Juz
7. Pengaturan (shortcut surah, notifikasi, manajemen target)

## 7. Model Data (ringkas)
- **surah**(number PK, name, english_name, english_name_translation, revelation_type, ayah_count) — read-only.
- **ayah**(number PK, surah_number FK, number_in_surah, juz, manzil, page, ruku, hizb_quarter, sajda, sajda_id, sajda_obligatory, sajda_recommended) — read-only, sumber metadata.
- **bookmark**(id PK, page UNIQUE, note nullable, created_at).
- **khatam_target**(id PK, start_date, target_days, sessions_per_day, total_pages=604, is_active, status[pending/active/done/archived], last_read_page nullable, created_at). *(hanya 1 yang `is_active=true`; `last_read_page` manual, nullable, tunggal per target)*
- **khatam_schedule**(id PK, target_id FK, day_index, session_index, start_page, end_page, status[pending/done]).
- **setting**(key PK, value) — shortcut surah (JSON list id), preferensi notifikasi (enabled, time), dsb.

## 8. Aturan Bisnis Utama
- Range halaman valid: 1–604.
- Mode jadwal: navigasi dikunci ketat ke `[start_page, end_page]` sesi aktif.
- Generasi jadwal menutup tepat 1..604 (tanpa celah/duplikat/overflow); distribusi sisa deterministik (ke hari/sesi awal).
- Bisa banyak target; **hanya satu target aktif** pada satu waktu (dipilih user). Target bisa dihapus.
- `last_read_page` target: manual, tunggal per target (set baru menggantikan yang lama), bisa dihapus; terpisah dari bookmark biasa.
- Notifikasi hanya untuk target aktif dan saat pengingat diaktifkan.

## 9. Non-Fungsional
- **Performa**: pindah halaman instan; preload halaman sebelah; cache image memory.
- **Offline**: seluruh fitur inti berjalan tanpa internet.
- **UX**: gesture swipe konsisten; gambar tajam, aspect ratio terjaga (tanpa distorsi).
- **Aset/Branding**: font `Amiri Quran Regular.ttf` (`assets/font/`), logo `logo.png` (`assets/image/`) terdaftar di `pubspec.yaml`.
- **Kompatibilitas**: Android & iOS (Flutter stable).
- **Aksesibilitas dasar**: target sentuh layak, kontras teks UI memadai.
- **Ukuran**: aset PNG besar — pertimbangkan kompresi/ukuran APK/IPA.

## 10. Kriteria Penerimaan
- PNG tampil benar (portrait: pas lebar; landscape: pas lebar, scroll vertikal) dari `assets/alquran/1.png..604.png`.
- Swipe kanan=next, kiri=prev; batas 1–604 terjaga.
- Bookmark bisa tambah/lihat/hapus/lompat dan tersimpan lokal.
- Bisa buat beberapa target, set satu target aktif, hapus target.
- Jadwal 30 hari/4 sesi mencakup 604 halaman penuh, terdistribusi deterministik, tanpa celah/tumpang tindih.
- Mode jadwal mengunci navigasi hanya pada rentang sesi.
- Halaman terakhir target: manual set/pindah/hapus; “Lanjutkan Bacaan” membuka halaman terakhir yang ditandai.
- Dashboard menampilkan sambutan (termasuk basmalah Amiri Quran), progres target aktif, CTA buat/lanjut, shortcut surah.
- Pencarian surah & juz mengarah ke halaman yang benar.
- Notifikasi pengingat berjalan untuk target aktif sesuai pengaturan waktu dan membuka aksi lanjut baca.
