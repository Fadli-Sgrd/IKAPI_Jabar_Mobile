import 'package:flutter/material.dart';

// ============================================================
// WARNA & TEMA IKAPI JABAR E-BOOK STORE (LIGHT & DARK MODE)
// ============================================================
// Mengadopsi palet warna resmi dari IKAPI_JABAR_APP (resources/css/app.css):
// Primary: #673DE6, Primary Deep: #2F1C6A, Accent: #9D99FF, Soft: #F5F6FF

class AppColors {
  static const Color primary = Color(0xFF673DE6);
  static const Color primaryHover = Color(0xFF5025D1);
  static const Color primaryDeep = Color(0xFF2F1C6A);
  static const Color accent = Color(0xFF9D99FF);

  static const Color background = Color(0xFFF5F6FF);
  static const Color surfaceNeutral = Color(0xFFF5F5F6);
  static const Color textDark = Color(0xFF1F1C2E);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  // Dark Mode Palette
  static const Color darkBackground = Color(0xFF110F1D);
  static const Color darkCard = Color(0xFF1C1830);
  static const Color darkInput = Color(0xFF262140);
  static const Color darkBorder = Color(0xFF312A52);
  static const Color darkText = Color(0xFFF4F3FF);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [primaryDeep, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const List<Color> coverPalettes = [
    Color(0xFF673DE6),
    Color(0xFF2F1C6A),
    Color(0xFF059669),
    Color(0xFFD97706),
    Color(0xFF0284C7),
    Color(0xFFBE185D),
  ];
}

class AppTheme {
  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, width: 1.6),
        errorBorder: _border(AppColors.danger),
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkCard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkCard,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: _border(AppColors.darkBorder),
        enabledBorder: _border(AppColors.darkBorder),
        focusedBorder: _border(AppColors.accent, width: 1.6),
        errorBorder: _border(AppColors.danger),
      ),
    );
  }
}
