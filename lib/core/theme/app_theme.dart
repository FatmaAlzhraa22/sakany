import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

ThemeData buildAppTheme() {
  final base = GoogleFonts.cairoTextTheme();

  final textTheme = base.copyWith(
    headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark),
    headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textDark),
    titleLarge: base.titleLarge?.copyWith(
        fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark),
    titleMedium: base.titleMedium?.copyWith(
        fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark),
    bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15, color: AppColors.textDark),
    bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 13.5, color: AppColors.textDark),
    bodySmall: base.bodySmall?.copyWith(
        fontSize: 12, color: AppColors.textMuted),
    labelLarge: base.labelLarge?.copyWith(
        fontSize: 15, fontWeight: FontWeight.w700),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.mint,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.cream,
    ),
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textDark,
    ),
    cardTheme: CardThemeData(
      color: AppColors.cream,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mint,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),
  );
}
