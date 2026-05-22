import 'package:flutter/material.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor:   AppColors.primary,
      primary:     AppColors.primary,
      secondary:   AppColors.accent,
      background:  AppColors.background,
      surface:     AppColors.surface,
      error:       AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Inter',

    appBarTheme: const AppBarTheme(
      backgroundColor:  AppColors.surface,
      foregroundColor:  AppColors.textPrimary,
      elevation:        0,
      centerTitle:      false,
      titleTextStyle: TextStyle(
        color:       AppColors.textPrimary,
        fontSize:    18,
        fontWeight:  FontWeight.w700,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize:     const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize:     const Size(double.infinity, 52),
        side:            const BorderSide(color: AppColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled:           true,
      fillColor:        AppColors.surface,
      contentPadding:   const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: AppColors.error),
      ),
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
    ),

    cardTheme: CardThemeData(
      color:       AppColors.surface,
      elevation:   0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side:         const BorderSide(color: AppColors.divider),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor:       AppColors.background,
      selectedColor:         AppColors.primary.withOpacity(0.12),
      labelStyle:            const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      side:                  const BorderSide(color: AppColors.divider),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding:               const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),

    dividerTheme: const DividerThemeData(
      color:     AppColors.divider,
      thickness: 1,
      space:     1,
    ),
  );
}
