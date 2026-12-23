# Flutter UI Design System & Color Palette Specification

Dokumen ini dirancang sebagai panduan teknis dan konteks instruksi untuk AI Agent dalam menerapkan sistem desain dan palet warna pada aplikasi Android berbasis **Flutter (Material 3)**.

## 1. Visual Identity & Mood

* **Tema Utama:** Calm, Classic, Minimalist, Serene, & Clean.
* **Karakter:** Kombinasi warna biru gelap yang tegas (*Navy/Deep Navy*), aksen penyeimbang (*Teal/Steel Blue*), serta latar belakang lembut (*Beige, White, Pale Blue*).
* **Standar UI:** Material Design 3 (`useMaterial3: true`).

## 2. Color Palette Tokens

### A. Primary Palette (Warna Utama)

| Token Name | Hex Code | Flutter Color | Peran / Kegunaan Utama (Light Mode) | 
| ----- | ----- | ----- | ----- | 
| **Navy** | `#0D1B2A` | `Color(0xFF0D1B2A)` | Brand primary, Header utama, Teks judul utama. | 
| **Teal** | `#4B6B7C` | `Color(0xFF4B6B7C)` | Secondary accent, Tombol sekunder, Icon aktif, Floating Action Button (alternatif). | 
| **Sky Blue** | `#C8D9E6` | `Color(0xFFC8D9E6)` | Surface variant, Background chip/badge, Highlight lembut, Border halus. | 
| **Beige** | `#F2EFE7` | `Color(0xFFF2EFE7)` | Warm background alternatif, Card surface tertentu, Section divider area. | 
| **White** | `#FFFFFF` | `Color(0xFFFFFFFF)` | Surface utama, Card background, Teks di atas warna gelap. | 

### B. Extended Blue Scale (Gradasi & Variasi)

| Token Name | Hex Code | Flutter Color | Peran / Kegunaan | 
| ----- | ----- | ----- | ----- | 
| **Deep Navy** | `#1B263B` | `Color(0xFF1B263B)` | Surface/Card di Dark Mode, Container gelap, Teks sub-judul kontras tinggi. | 
| **Steel Blue** | `#3D5A80` | `Color(0xFF3D5A80)` | Interactive states (hover/focus), Outline button, Teks link/aksi. | 
| **Airy Blue** | `#98B4C7` | `Color(0xFF98B4C7)` | Border input field, Divider tegas, Icon tidak aktif di Light Mode, Aksen sekunder di Dark Mode. | 
| **Pale Blue** | `#D8E6F2` | `Color(0xFFD8E6F2)` | Shimmer base, Background container info, Disabled button background. | 
| **Ice Blue** | `#EAF2F8` | `Color(0xFFEAF2F8)` | Scaffold background utama (Light Mode), Teks utama (Dark Mode). | 

### C. Dark Mode Palette Mapping (Pemetaan Khusus Dark Mode)

Gunakan pemetaan ini agar nuansa *calm & classic* tetap terjaga dengan kontras yang nyaman di mata pada kondisi cahaya redup:

| Peran UI (Dark Mode) | Token Name | Hex Code | Flutter Color | Keterangan Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| **Scaffold Background** | **Navy** | `#0D1B2A` | `Color(0xFF0D1B2A)` | Latar belakang utama layar aplikasi. |
| **Card / Surface** | **Deep Navy** | `#1B263B` | `Color(0xFF1B263B)` | Permukaan kartu, bottom sheet, dialog, & input field. |
| **Elevated Surface / Hover** | **Steel Blue** | `#3D5A80` | `Color(0xFF3D5A80)` | Container yang menonjol, chip aktif, border tegas. |
| **Primary Accent / Action** | **Sky Blue** | `#C8D9E6` | `Color(0xFFC8D9E6)` | Tombol utama (`ElevatedButton`), ikon terpilih, indicator aktif. |
| **Secondary Accent** | **Airy Blue** | `#98B4C7` | `Color(0xFF98B4C7)` | Tombol sekunder, badge informasi, ikon navigasi tidak aktif. |
| **Warm Highlight (Opsional)** | **Beige** | `#F2EFE7` | `Color(0xFFF2EFE7)` | Digunakan sangat selektif untuk teks *badge* spesial atau aksen hangat. |
| **Text Primary** | **Ice Blue** | `#EAF2F8` | `Color(0xFFEAF2F8)` | Judul, paragraf utama (lebih lembut daripada putih murni `#FFFFFF`). |
| **Text Secondary** | **Airy Blue** | `#98B4C7` | `Color(0xFF98B4C7)` | Sub-judul, label, caption, metadata. |
| **Text Muted / Hint** | **Teal** | `#4B6B7C` | `Color(0xFF4B6B7C)` | Placeholder input field, teks disabled. |
| **Border & Divider** | **Steel Blue** | `#3D5A80` | `Color(0xFF3D5A80)` | Garis tepi kartu (`1px`), pemisah list item. |

## 3. Flutter Implementation Specification

### A. File: `lib/core/theme/app_colors.dart`

```dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color navy = Color(0xFF0D1B2A);
  static const Color teal = Color(0xFF4B6B7C);
  static const Color skyBlue = Color(0xFFC8D9E6);
  static const Color beige = Color(0xFFF2EFE7);
  static const Color white = Color(0xFFFFFFFF);

  // Extended Scale
  static const Color deepNavy = Color(0xFF1B263B);
  static const Color steelBlue = Color(0xFF3D5A80);
  static const Color airyBlue = Color(0xFF98B4C7);
  static const Color paleBlue = Color(0xFFD8E6F2);
  static const Color iceBlue = Color(0xFFEAF2F8);

  // Semantic - Light Mode
  static const Color textPrimaryLight = navy;
  static const Color textSecondaryLight = teal;
  static const Color borderLight = skyBlue;

  // Semantic - Dark Mode
  static const Color backgroundDark = navy;
  static const Color surfaceDark = deepNavy;
  static const Color textPrimaryDark = iceBlue;
  static const Color textSecondaryDark = airyBlue;
  static const Color textMutedDark = teal;
  static const Color borderDark = steelBlue;
}
```

### B. File: `lib/core/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.iceBlue,
      colorScheme: const ColorScheme.light(
        primary: AppColors.navy,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.skyBlue,
        onPrimaryContainer: AppColors.navy,
        secondary: AppColors.teal,
        onSecondary: AppColors.white,
        secondaryContainer: AppColors.beige,
        onSecondaryContainer: AppColors.deepNavy,
        surface: AppColors.white,
        onSurface: AppColors.navy,
        surfaceContainerHighest: AppColors.paleBlue,
        outline: AppColors.airyBlue,
        outlineVariant: AppColors.skyBlue,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.skyBlue, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.steelBlue,
          side: const BorderSide(color: AppColors.steelBlue, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: const TextStyle(color: AppColors.airyBlue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.skyBlue),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.skyBlue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.steelBlue, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.paleBlue,
        thickness: 1,
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.skyBlue,
        onPrimary: AppColors.navy,
        primaryContainer: AppColors.steelBlue,
        onPrimaryContainer: AppColors.iceBlue,
        secondary: AppColors.airyBlue,
        onSecondary: AppColors.navy,
        secondaryContainer: AppColors.teal,
        onSecondaryContainer: AppColors.white,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.iceBlue,
        surfaceContainerHighest: AppColors.teal,
        outline: AppColors.teal,
        outlineVariant: AppColors.steelBlue,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.iceBlue,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.skyBlue,
          foregroundColor: AppColors.navy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.skyBlue,
          side: const BorderSide(color: AppColors.borderDark, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        hintStyle: const TextStyle(color: AppColors.textMutedDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.skyBlue, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        thickness: 1,
      ),
    );
  }
}
```

## 4. Agentic AI Rules & Constraints (Aturan Wajib untuk AI)

Saat men-generate atau memodifikasi kode UI Flutter di proyek ini, AI Agent **WAJIB** mematuhi aturan berikut:

1. **No Hardcoded Colors:** Dilarang menulis `Color(0xFF...)` atau `Colors.blue` secara langsung di dalam widget. Selalu gunakan `Theme.of(context).colorScheme` atau konstanta dari `AppColors`.
2. **Dark Mode Support:** Pastikan setiap halaman yang dibuat tetap terbaca dengan jelas di Light Mode maupun Dark Mode dengan mengandalkan token `ColorScheme` (atau pengecekan brightness jika menggunakan `AppColors`).
3. **Minimalist Elevation:** Gunakan gaya *flat design* dengan border tipis (`1px` dengan warna `skyBlue` pada Light Mode atau `steelBlue` pada Dark Mode) alih-alih shadow yang tebal.
4. **Usage of Beige (`#F2EFE7`):** Gunakan warna Beige secara selektif sebagai pemanis/aksen hangat pada banner, highlight section, atau tag tertentu di Light Mode agar aplikasi tidak terasa terlalu dingin.
5. **Contrast Check:** Pastikan teks utama selalu memiliki kontras tinggi (`navy` di atas latar terang, `iceBlue`/`white` di atas latar gelap).

## 5. Cara Penggunaan di Prompt AI Agentic

Anda dapat merujuk file ini saat memberikan perintah ke AI Agent (seperti Cursor, Windsurf, Claude Code, atau lainnya):

> *"Tolong buatkan halaman Dashboard untuk aplikasi Flutter ini. Ikuti aturan warna, theme (Light & Dark Mode), dan styling yang ada di file `@design_system.md`."*