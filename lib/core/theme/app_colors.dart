import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color navy = Color(0xFF0D1B2A);
  static const Color teal = Color(0xFF4B6B7C);
  static const Color skyBlue = Color(0xFFC8D9E6);
  static const Color beige = Color(0xFFF2EFE7);
  static const Color white = Color(0xFFF9F6EE);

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

  // Status (semantic, centralized)
  static const Color error = Color(0xFFC94A4A);
  static const Color success = Color(0xFF4F8A6A);
  static const Color warning = Color(0xFFD89B5A);

  // Backward-compatible aliases (map old tokens to design system)
  static const Color primary = navy;
  static const Color primaryDark = deepNavy;
  static const Color primaryLight = skyBlue;
  static const Color accent = teal;
  static const Color accentSoft = beige;
  static const Color background = iceBlue;
  static const Color surface = white;
  static const Color surfaceMuted = paleBlue;
  static const Color textPrimary = navy;
  static const Color textSecondary = teal;
  static const Color textOnPrimary = white;
  static const Color border = skyBlue;
}
