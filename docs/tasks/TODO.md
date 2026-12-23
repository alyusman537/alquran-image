# TODO — Khatmilku

> Master checklist. Setiap item punya Task ID yang merujuk ke `BACKEND-TASKS.md` / `FRONTEND-TASKS.md`.

## Legend
- [ ] TODO  |  [~] IN PROGRESS  |  [x] DONE
- Prioritas: P0 blocker, P1 MVP, P2 penting, P3 nice-to-have

---

## Foundation
- [x] BE-001 Project Setup (Flutter) — P0
- [x] BE-002 Asset & Font Registration (`assets/alquran/1.png..604.png`, Amiri Quran, logo) — P0
- [x] FE-001 App Shell & Routing — P0
- [x] FE-002 Design System & Theme (AmiriQuran, warna, komponen) — P1

## Database & Data Layer
- [x] BE-003 Database Setup & Migration (surah/ayah + tabel app) — P0
- [x] BE-004 Domain Models — P0
- [x] BE-005 Quran Metadata Repository (surah/juz/halaman) — P0
- [x] BE-010 Settings Repository (shortcut, preferensi notifikasi) — P1

## Reader (Mushaf PNG)
- [x] BE-012 Reader Navigation Guard (lock 1..604 / range jadwal) — P0
- [x] FE-003 Splash Screen (logo + "Khatmilku") — P0
- [x] FE-005 Quran Reader Mode Biasa (swipe kanan=next, kiri=prev, portrait/landscape) — P0
- [x] FE-006 Reader Jump-to-Page & Page Info — P1
- [x] FE-015 Responsive & Orientation Handling — P1

## Bookmark (Baca Biasa)
- [x] BE-006 Bookmark Repository (toggle, unique page) — P1
- [x] FE-007 Bookmark UI (toggle di reader + daftar bookmark) — P1

## Target Khatam & Jadwal
- [x] BE-008 Schedule Generator Service (deterministik, 1..604, distribusi sisa) — P0
- [x] BE-007 Khatam Target & Schedule Repository (multi target, 1 aktif, hapus, last_read_page) — P0
- [x] BE-009 Progress & Resume Service — P1
- [x] FE-008 Target Khatam List & Management (buat/banyak target, set aktif, hapus) — P0
- [x] FE-009 Create Target Form (target_days, sessions_per_day, start_date) — P0
- [x] FE-010 Target Detail & Schedule View (hari/sesi, progres) — P1
- [x] FE-011 Reader Mode Jadwal Terkunci (range lock, last read manual set/move/clear) — P0

## Dashboard
- [x] FE-004 Dashboard Screen (sambutan+basmalah, progres, CTA buat/lanjut, shortcut surah) — P0

## Pencarian
- [x] FE-012 Pencarian Surah & Juz — P1

## Pengaturan & Notifikasi
- [x] BE-011 Notification Service (local scheduled, permission, deep link lanjut baca) — P1
- [x] FE-013 Pengaturan (shortcut surah, notifikasi, manajemen target, reset) — P1
- [x] FE-014 Notifikasi UX & Permission Handling — P1

## Quality & Polish
- [x] BE-014 Logging & Error Handling — P2
- [x] FE-016 Empty, Loading, Error States — P2
- [x] BE-013 Data Layer Testing (schedule generator, guard, repo) — P1
- [x] FE-017 Widget/Integration Testing — P2

---

## Dependency (ringkas)
- BE-001 → BE-002, BE-003, FE-001
- BE-003 → BE-004 → BE-005/BE-006/BE-007/BE-010
- BE-008 → BE-007/BE-009/BE-012/FE-009/FE-011
- BE-005/BE-007/BE-009/BE-010 → FE-004
- BE-012 + FE-005 → FE-011
- BE-011 → FE-013/FE-014

## Catatan Keputusan (dari PRD)
- Halaman PNG: `assets/alquran/1.png` s.d. `604.png` (604 halaman).
- Swipe: kanan = next, kiri = prev.
- Target: bisa banyak, hanya 1 aktif, bisa dihapus.
- Last read page (target): manual set/pindah/hapus, tunggal per target.
- Notifikasi pengingat: ya (untuk target aktif).
- Font: `assets/font/Amiri Quran Regular.ttf`. Logo: `assets/image/logo.png`.
