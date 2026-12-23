# FRONTEND TASKS — Khatmilku (Flutter)

> Sumber: `PRD.md`. Aplikasi Flutter (UI = frontend). Semua task mengacu ke PRD & data layer (BE-*).

---

### FE-001 — App Shell & Routing
Status: DONE
Priority: P0
Depends On: BE-001
Description: Setup app shell, tema dasar, dan routing.
Implementation:
- Konfigurasi `MaterialApp` (tema, font default, lokal).
- Named routes / go_router: splash, dashboard, reader, bookmark, target list/detail/create, search, settings.
- Struktur folder feature-based (`lib/features/<feature>/...`).
Acceptance Criteria:
- [ ] Semua route utama terdaftar dan dapat dinavigasi.
- [ ] Back navigation bekerja benar di Android/iOS.
- [ ] Tema konsisten (warna, typography).
Files:
- `lib/app.dart`
- `lib/core/router/app_router.dart`
- `lib/core/theme/app_theme.dart`
Notes: PRD Feature 6 (Navigasi).

---

### FE-002 — Design System & Theme
Status: DONE
Priority: P1
Depends On: BE-002, FE-001
Description: Definisikan design system dasar (warna, typography, komponen).
Implementation:
- Warna primer/sekunder (nuansa islami/tenang), surface, text, status.
- Typography: teks UI (sans) + teks Arab memakai font family `AmiriQuran`.
- Komponen dasar: app button, card, progress bar, empty state, confirm dialog, snackbar.
- Style konsisten untuk AppBar, bottom sheet, list tile.
Acceptance Criteria:
- [ ] Font `AmiriQuran` terpakai untuk basmalah/teks Arab.
- [ ] Komponen reusable dipakai di minimal 2 layar.
- [ ] Kontras teks terbaca.
Files:
- `lib/core/theme/app_theme.dart`
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_text_styles.dart`
- `lib/shared/widgets/*`
Notes: PRD 3 (Font/Logo), 9 (Aksesibilitas dasar).

---

### FE-003 — Splash Screen
Status: DONE
Priority: P0
Depends On: BE-002, FE-001
Description: Layar splash dengan logo dan nama app.
Implementation:
- Tampilkan `assets/image/logo.png` + teks "Khatmilku".
- Inisialisasi DB/service (await) lalu navigate ke Dashboard.
- Durasi minimal singkat agar tidak flicker.
Acceptance Criteria:
- [ ] Logo dan nama tampil saat app dibuka.
- [ ] Setelah init selesai, otomatis pindah ke Dashboard.
- [ ] Tidak ada back ke splash dari Dashboard.
Files:
- `lib/features/splash/splash_screen.dart`
Notes: PRD 5.1.

---

### FE-004 — Dashboard Screen
Status: DONE
Priority: P0
Depends On: BE-005, BE-007, BE-009, BE-010, FE-001, FE-002
Description: Halaman dashboard utama.
Implementation:
- Sambutan: "Assalamu'alaikum, Semangat Khatam!" + "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ" (AmiriQuran).
- Kartu progres target aktif: hari ke-x/y, halaman selesai/604, persen, progres sesi hari ini; empty state + CTA bila belum ada target aktif.
- Tombol "Buat Jadwal" dan "Lanjutkan Bacaan".
- Grid/list shortcut surah (dari setting); tap buka reader mode biasa ke halaman awal surah.
- Entry ke Pencarian, Bookmark, Pengaturan.
Acceptance Criteria:
- [ ] Sambutan dan basmalah tampil dengan font AmiriQuran.
- [ ] Progres menampilkan data target aktif yang benar.
- [ ] "Lanjutkan Bacaan" membuka halaman terakhir (atau fallback sesi berikutnya).
- [ ] "Buat Jadwal" membuka form target.
- [ ] Shortcut surah tampil sesuai pengaturan dan navigasi ke halaman benar.
- [ ] Empty state muncul saat tidak ada target aktif.
Files:
- `lib/features/dashboard/dashboard_screen.dart`
- `lib/features/dashboard/widgets/progress_card.dart`
- `lib/features/dashboard/widgets/surah_shortcut_grid.dart`
Notes: PRD 5.2.

---

### FE-005 — Quran Reader (Mode Biasa)
Status: DONE
Priority: P0
Depends On: BE-002, BE-005, BE-006, BE-012, FE-001
Description: Layar baca mushaf PNG mode biasa.
Implementation:
- Render gambar `assets/alquran/{page}.png`.
- Swipe ke kanan = next (page+1), swipe ke kiri = prev (page-1).
- Batas 1..604.
- Portrait: lebar = lebar layar, tinggi otomatis (fit width).
- Landscape: lebar = lebar layar, tinggi otomatis; konten dapat di-scroll vertikal.
- AppBar/overlay info: nomor halaman, surah, juz.
- Aksi: jump to page, toggle bookmark, buka daftar bookmark.
- Preload halaman sebelah (prev/next) untuk performa.
Acceptance Criteria:
- [ ] Halaman 1 menampilkan `1.png`, dst.
- [ ] Swipe kanan membuka halaman berikutnya, swipe kiri membuka sebelumnya.
- [ ] Tidak bisa lewat batas 1 atau 604.
- [ ] Portrait: gambar pas lebar layar tanpa distorsi.
- [ ] Landscape: gambar pas lebar layar, bisa scroll atas-bawah.
- [ ] Info halaman/surah/juz sesuai data.
Files:
- `lib/features/reader/reader_screen.dart`
- `lib/features/reader/widgets/quran_page_view.dart`
- `lib/features/reader/widgets/reader_overlay.dart`
- `lib/features/reader/controllers/reader_controller.dart`
Notes: PRD 5.3. Arah swipe sesuai permintaan (kanan=next, kiri=prev).

---

### FE-006 — Reader Jump-to-Page & Page Info
Status: DONE
Priority: P1
Depends On: BE-005, FE-005
Description: Lompat ke halaman dan tampilkan info posisi.
Implementation:
- Dialog/bottom sheet input nomor halaman (1-604) dengan validasi.
- Tampilkan info halaman saat ini: surah, juz, halaman x/604.
- (Opsional) slider/quick jump.
Acceptance Criteria:
- [ ] Input halaman valid melompat ke halaman tujuan.
- [ ] Input di luar 1-604 ditolak dengan pesan.
- [ ] Info surah/juz halaman saat ini tampil benar.
Files:
- `lib/features/reader/widgets/jump_to_page_dialog.dart`
- `lib/features/reader/widgets/page_info_sheet.dart`

---

### FE-007 — Bookmark UI (Mode Biasa)
Status: DONE
Priority: P1
Depends On: BE-006, FE-005
Description: UI bookmark halaman di reader dan daftar bookmark.
Implementation:
- Tombol toggle bookmark di reader (ikon filled/outlined).
- Layar daftar bookmark: tampil page, info surah/juz, created_at, note.
- Aksi: tap untuk buka halaman, hapus (swipe/confirm).
- Empty state saat belum ada bookmark.
Acceptance Criteria:
- [ ] Toggle di reader mengubah status bookmark halaman saat ini.
- [ ] Daftar bookmark menampilkan semua bookmark tersimpan.
- [ ] Tap bookmark membuka reader di halaman tersebut.
- [ ] Hapus bookmark memperbarui daftar.
Files:
- `lib/features/bookmark/bookmark_list_screen.dart`
- `lib/features/reader/widgets/bookmark_button.dart`
Notes: PRD 5.4. Bookmark terpisah dari last_read_page target.

---

### FE-008 — Target Khatam List & Management
Status: DONE
Priority: P0
Depends On: BE-007, FE-001, FE-002
Description: Layar daftar target khatam, set aktif, hapus.
Implementation:
- List semua target (aktif, nonaktif, selesai) dengan ringkasan (periode, hari, sesi/hari, progres).
- Tandai target aktif dengan jelas.
- Aksi: set aktif, buka detail, hapus (konfirmasi).
- FAB/tombol buat target baru.
Acceptance Criteria:
- [ ] Semua target tampil.
- [ ] User bisa set satu target aktif; indikator aktif berpindah.
- [ ] Hapus target menampilkan konfirmasi dan menghapus target+jadwal.
- [ ] Bisa membuat lebih dari satu target.
Files:
- `lib/features/khatam/target_list_screen.dart`
- `lib/features/khatam/widgets/target_card.dart`

---

### FE-009 — Create Target Form
Status: DONE
Priority: P0
Depends On: BE-007, BE-008, FE-001, FE-002
Description: Form pembuatan target khatam dan generate jadwal.
Implementation:
- Input: `target_days` (angka), `sessions_per_day` (angka), `start_date` (date picker, default hari ini).
- Validasi: >0, numerik, wajar (batasi sesuai kebutuhan UX).
- Preview ringkas: total 604 halaman, estimasi halaman/hari & sesi.
- Submit: generate jadwal via BE-008, simpan target+schedule via BE-007.
- Opsi set sebagai target aktif saat dibuat.
Acceptance Criteria:
- [ ] Form validasi input tidak valid.
- [ ] Submit membuat target dan jadwal 1..604 lengkap.
- [ ] Setelah dibuat, user diarahkan ke detail target / daftar.
- [ ] Target baru bisa langsung dijadikan aktif.
Files:
- `lib/features/khatam/create_target_screen.dart`
- `lib/features/khatam/widgets/target_form.dart`
Notes: PRD 5.5.

---

### FE-010 — Target Detail & Schedule View
Status: DONE
Priority: P1
Depends On: BE-007, BE-009, FE-008
Description: Detail target dan daftar jadwal harian/sesi.
Implementation:
- Header: info target, progres total, status aktif.
- List hari (expandable) berisi sesi: rentang halaman, status pending/done.
- Tap sesi → buka Reader mode jadwal pada rentang sesi tersebut.
- Tampilkan `last_read_page` target (jika ada) dan aksi hapus tanda.
- Tombol "Lanjutkan Bacaan".
Acceptance Criteria:
- [ ] Jadwal harian/sesi tampil lengkap dan benar.
- [ ] Tap sesi membuka reader terkunci pada range sesi.
- [ ] Status sesi (done/pending) terlihat.
- [ ] Last read page tampil dan bisa dihapus.
Files:
- `lib/features/khatam/target_detail_screen.dart`
- `lib/features/khatam/widgets/schedule_day_tile.dart`
- `lib/features/khatam/widgets/schedule_session_tile.dart`

---

### FE-011 — Reader Mode Jadwal (Terkunci)
Status: DONE
Priority: P0
Depends On: BE-007, BE-009, BE-012, FE-005
Description: Mode baca terkunci sesuai rentang sesi jadwal.
Implementation:
- Reader menerima parameter mode=jadwal + `startPage/endPage` + `targetId/scheduleId`.
- Navigasi swipe/goto dibatasi ke `[startPage, endPage]` (pakai BE-012 guard).
- Percobaan keluar range: blok + feedback singkat (snackbar/haptic).
- Indikator "Hari X, Sesi Y — Hal. start–end".
- Tombol manual "Tandai Halaman Terakhir" (simpan last_read_page target).
- Aksi hapus tanda halaman terakhir (dari detail target/reader sesuai UX).
- Saat mencapai endPage: tawarkan tandai sesi selesai / update progres.
Acceptance Criteria:
- [ ] Tidak bisa buka halaman di luar range sesi.
- [ ] Swipe kanan di endPage tidak pindah; swipe kiri di startPage tidak pindah.
- [ ] Indikator hari/sesi/range tampil.
- [ ] Tandai halaman terakhir manual menyimpan page; pindah tanda mengganti yang lama.
- [ ] Hapus tanda mengosongkan last_read_page.
- [ ] "Lanjutkan Bacaan" dari dashboard membuka last_read_page target aktif.
Files:
- `lib/features/reader/reader_screen.dart`
- `lib/features/reader/controllers/reader_controller.dart`
- `lib/features/reader/widgets/schedule_indicator.dart`
- `lib/features/reader/widgets/mark_last_page_button.dart`
Notes: PRD 5.6. Last read page manual, tunggal, bisa dihapus.

---

### FE-012 — Pencarian Surah & Juz
Status: DONE
Priority: P1
Depends On: BE-005, FE-001, FE-005
Description: Layar pencarian/browse surah dan juz.
Implementation:
- Tab/filter: Surah | Juz.
- Surah: list 114 surah + search bar (nomor, nama Arab, latin, terjemahan).
- Juz: list juz 1–30 dengan halaman awal.
- Tap hasil → buka Reader mode biasa di halaman awal surah/juz.
Acceptance Criteria:
- [ ] Pencarian surah menampilkan hasil yang relevan.
- [ ] Daftar juz menampilkan 1–30 dengan halaman awal benar.
- [ ] Tap item membuka halaman yang benar di reader.
Files:
- `lib/features/search/search_screen.dart`
- `lib/features/search/widgets/surah_list_tab.dart`
- `lib/features/search/widgets/juz_list_tab.dart`

---

### FE-013 — Pengaturan
Status: DONE
Priority: P1
Depends On: BE-010, BE-011, FE-001
Description: Layar pengaturan aplikasi.
Implementation:
- Kelola shortcut surah dashboard: pilih/tambah/hapus/urutkan (multi-select dari daftar surah).
- Notifikasi pengingat: toggle enable/disable, pilih waktu (time picker), status izin.
- Manajemen target (link ke list target / aksi cepat set aktif).
- Info app/versi.
- Reset data lokal (konfirmasi berbahaya).
Acceptance Criteria:
- [ ] Perubahan shortcut tercermin di Dashboard.
- [ ] Toggle/waktu notifikasi tersimpan dan menjadwalkan ulang notifikasi.
- [ ] Saat izin notifikasi ditolak, UI menampilkan status dan arahan.
- [ ] Reset data membersihkan data user setelah konfirmasi.
Files:
- `lib/features/settings/settings_screen.dart`
- `lib/features/settings/widgets/shortcut_surah_picker.dart`
- `lib/features/settings/widgets/notification_setting_tile.dart`

---

### FE-014 — Notifikasi UX & Permission Handling
Status: DONE
Priority: P1
Depends On: BE-011, FE-013
Description: Alur izin notifikasi dan handling tap notifikasi.
Implementation:
- Minta izin saat pertama kali user mengaktifkan pengingat.
- Tampilkan pesan jika izin ditolak (dan cara mengaktifkan dari system settings).
- Handle notification tap → navigasi ke Dashboard/Continue Reading target aktif.
- Pastikan tidak crash saat payload kosong/target tidak ada.
Acceptance Criteria:
- [ ] Izin diminta pada momen yang tepat (saat enable).
- [ ] Tap notifikasi membuka aksi lanjut baca target aktif.
- [ ] Jika tidak ada target aktif, tap notifikasi membuka Dashboard dengan state aman.
Files:
- `lib/features/settings/widgets/notification_setting_tile.dart`
- `lib/core/router/app_router.dart`
- `lib/data/services/notification_service.dart`

---

### FE-015 — Responsive & Orientation Handling
Status: DONE
Priority: P1
Depends On: FE-004, FE-005
Description: Pastikan layout benar di portrait & landscape.
Implementation:
- Portrait reader: image width = screen width, height auto.
- Landscape reader: image width = screen width, height auto, scroll vertikal.
- Dashboard/list adaptif terhadap ukuran layar.
- Test di berbagai ukuran (phone kecil/besar, tablet opsional).
Acceptance Criteria:
- [ ] Tidak ada overflow di portrait/landscape.
- [ ] Gambar mushaf tidak terdistorsi (aspect ratio terjaga).
- [ ] Landscape dapat scroll vertikal untuk membaca keseluruhan halaman.
Files:
- `lib/features/reader/widgets/quran_page_view.dart`
- `lib/features/dashboard/dashboard_screen.dart`

---

### FE-016 — Empty, Loading, Error States
Status: DONE
Priority: P2
Depends On: FE-004, FE-005, FE-007, FE-008, FE-012
Description: State UI yang konsisten untuk loading/empty/error.
Implementation:
- Loading indicator saat init DB/ambil data.
- Empty state: belum ada target aktif, belum ada bookmark, belum ada shortcut, pencarian kosong.
- Error state: gagal load aset/DB dengan aksi retry.
Acceptance Criteria:
- [ ] Tidak ada layar blank saat data kosong.
- [ ] Pesan empty state jelas dan ada CTA jika relevan.
- [ ] Error menampilkan aksi ulang yang berfungsi.
Files:
- `lib/shared/widgets/empty_state.dart`
- `lib/shared/widgets/error_state.dart`
- `lib/shared/widgets/loading_state.dart`

---

### FE-017 — Widget/Integration Testing
Status: DONE
Priority: P2
Depends On: FE-004, FE-005, FE-009, FE-011
Description: Test UI kritikal.
Implementation:
- Widget test: dashboard empty/active state, bookmark toggle, target form validation.
- Widget test: reader lock (tidak pindah keluar range).
- Integration smoke: buat target → generate jadwal → lanjut baca → tandai terakhir.
Acceptance Criteria:
- [ ] Test kritikal lulus.
- [ ] Form target menolak input tidak valid.
- [ ] Reader jadwal tidak navigasi keluar range.
Files:
- `test/features/dashboard/*`
- `test/features/reader/*`
- `test/features/khatam/*`
