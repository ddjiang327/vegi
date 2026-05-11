import 'package:flutter/material.dart';

class AppColors {
  // Primary greens
  static const primary = Color(0xFF43A047);
  static const primaryDark = Color(0xFF2E7D32);
  static const primaryDeep = Color(0xFF1B5E20);
  static const primaryLight = Color(0xFF66BB6A);
  static const primarySurface = Color(0xFFF1F8E9);
  static const primaryBorder = Color(0xFFC8E6C9);

  // Backgrounds
  static const scaffold = Color(0xFFF7FAF7);
  static const card = Color(0xFFFFFFFF);
  static const inputBg = Color(0xFFF4F4F4);
  static const divider = Color(0xFFF0F0F0);

  // Text
  static const textPrimary = Color(0xFF111111);
  static const textSecondary = Color(0xFF555555);
  static const textHint = Color(0xFF9E9E9E);

  // Status
  static const statusBlue = Color(0xFF42A5F5);
  static const statusGreen = Color(0xFF66BB6A);
  static const statusOrange = Color(0xFFFFA726);
  static const statusRed = Color(0xFFEF5350);

  // Badge backgrounds
  static const badgeDoneBg = Color(0xFFE8F5E9);
  static const badgeDoneFg = Color(0xFF2E7D32);
  static const badgeTodoBg = Color(0xFFFFF8E1);
  static const badgeTodoFg = Color(0xFFF57F17);
  static const badgeBlueBg = Color(0xFFE3F2FD);
  static const badgeBlueFg = Color(0xFF1565C0);
}

class AppTextStyles {
  static const heading1 = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary,
  );
  static const heading2 = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );
  static const body = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static const bodyBold = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static const caption = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textHint,
  );
  static const captionBold = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textHint,
  );
  static const label = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.scaffold,
    fontFamily: 'PingFang SC',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.card,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 17, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      iconTheme: IconThemeData(color: AppColors.primary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
    ),
  );
}
