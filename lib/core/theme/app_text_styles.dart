import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String arabicFontFamily = 'AmiriQuran';

  static TextStyle heading(BuildContext context) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.3,
      );

  static TextStyle title(BuildContext context) => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.3,
      );

  static TextStyle subtitle(BuildContext context) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.4,
      );

  static TextStyle body(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontSize: 14,
      color: scheme.brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      height: 1.5,
    );
  }

  static TextStyle label(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: scheme.brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      letterSpacing: 0.2,
    );
  }

  static TextStyle arabic(BuildContext context) => TextStyle(
        fontFamily: arabicFontFamily,
        fontSize: 28,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.8,
      );

  static TextStyle arabicLarge(BuildContext context) => TextStyle(
        fontFamily: arabicFontFamily,
        fontSize: 36,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.8,
      );
}
